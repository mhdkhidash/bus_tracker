import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/bus_model.dart';
import '../models/stop_model.dart';

class BusRoutesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch unique stops and map to Stop model
  Future<List<Stop>> fetchUniqueStops() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('bus_route').get();

      final uniqueStops = <String, Stop>{};

      for (var doc in snapshot.docs) {
        final routeData = doc.data() as Map<String, dynamic>;

        // Loop through each stop in the route data
        routeData.forEach((stopName, stopData) {
          // If the stop is not already added to uniqueStops, add it
          if (!uniqueStops.containsKey(stopName)) {
            final stop = Stop.fromMap(stopName, stopData);
            uniqueStops[stopName] = stop;
          }
        });
      }

      // Return the values of the uniqueStops map as a list
      return uniqueStops.values.toList();
    } catch (e) {
      print('Error fetching unique stops: $e');
      return [];
    }
  }

  // Fetch buses traveling between selected stops
  Future<List<Bus>> fetchBusesBetweenStops(
      String fromStop, String toStop) async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('bus_route').get();

      final matchingBuses = <String>[];

      // Find bus names traveling between selected stops
      for (var doc in snapshot.docs) {
        final routeData = doc.data() as Map<String, dynamic>;
        final stopKeys = routeData.keys.toList();

        if (stopKeys.contains(fromStop) && stopKeys.contains(toStop)) {
          matchingBuses.add(doc.id);
        }
      }

      // Retrieve corresponding Bus objects from the "bus" collection
      List<Bus> buses = [];
      for (String busName in matchingBuses) {
        // Fetch the Bus data
        DocumentSnapshot busDoc =
            await _firestore.collection('bus').doc(busName).get();

        if (busDoc.exists) {
          final busData = busDoc.data() as Map<String, dynamic>;
          final bus = Bus.fromMap(busName, busData);

          // Fetch the stops for the bus
          DocumentSnapshot routeDoc =
              await _firestore.collection('bus_route').doc(busName).get();

          if (routeDoc.exists) {
            final routeData = routeDoc.data() as Map<String, dynamic>;
            final stops = routeData.entries
                .map((entry) => Stop.fromMap(entry.key, entry.value))
                .toList();

            // Sort stops by stopNo
            stops.sort((a, b) => a.stopNo.compareTo(b.stopNo));
            bus.stops = stops;
          }

          buses.add(bus);
        }
      }

      return buses;
    } catch (e) {
      print('Error fetching buses between stops: $e');
      return [];
    }
  }

  Stream<List<Map<String, dynamic>>> calculateBusStatusWithETAStream(
      List<Bus> buses, String fromStop,
      {double averageSpeed = 50.0}) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    return firestore
        .collection('bus')
        .snapshots()
        .asyncMap((busSnapshot) async {
      List<Map<String, dynamic>> busStatuses = [];

      for (var bus in buses) {
        if (bus.stops == null || bus.stops!.isEmpty) continue;

        // Filter the correct document for the bus
        final matchedDocs =
            busSnapshot.docs.where((doc) => doc.id == bus.name).toList();

        if (matchedDocs.isEmpty) {
          print("No matching bus document found for ${bus.name}");
          continue;
        }

        final data = matchedDocs.first.data();
        if (!data.containsKey('current')) {
          print("Current location field not found for ${bus.name}");
          continue;
        }

        final noOfAvailableSeat = data['vacant_seats'];
        final currentLocationData = data['current'];
        if (currentLocationData is! Map<String, dynamic>) {
          print("Invalid format for current location data for ${bus.name}");
          continue;
        }

        // Extract GeoPoint
        final geoPoint = currentLocationData['coordinates'];
        if (geoPoint is! GeoPoint) {
          print("Invalid format for coordinates in ${bus.name}");
          continue;
        }

        // Extract latitude and longitude directly
        final double busLatitude = geoPoint.latitude;
        final double busLongitude = geoPoint.longitude;

        // Find the `fromStop` details
        final fromStopDetails = bus.stops!.firstWhere(
          (stop) => stop.name == fromStop,
          orElse: () =>
              Stop(name: '', latitude: 0.0, longitude: 0.0, stopNo: -1),
        );

        if (fromStopDetails.stopNo == -1) {
          print('FromStop not found for bus: ${bus.name}');
          continue;
        }

        // Calculate distance to the fromStop
        double distanceToFromStop = Geolocator.distanceBetween(
          busLatitude,
          busLongitude,
          fromStopDetails.latitude ?? 0,
          fromStopDetails.longitude ?? 0,
        );
        print(distanceToFromStop);

        // Define distance thresholds for status determination
        const double atStopThreshold = 50.0; // 50 meters

        // Determine if the bus has passed the fromStop by checking if it's closer to a later stop
        bool hasPassedFromStop = false;
        double closestLaterStopDistance = double.infinity;
        double closestEarlierStopDistance = double.infinity;

        // Calculate distances to all stops and determine relative position
        for (var stop in bus.stops!) {
          if (stop.latitude == null || stop.longitude == null) continue;

          double distanceToStop = Geolocator.distanceBetween(
            busLatitude,
            busLongitude,
            stop.latitude!,
            stop.longitude!,
          );

          if (stop.stopNo > fromStopDetails.stopNo) {
            // This is a stop that comes after the fromStop
            if (distanceToStop < closestLaterStopDistance) {
              closestLaterStopDistance = distanceToStop;
            }
          } else if (stop.stopNo < fromStopDetails.stopNo) {
            // This is a stop that comes before the fromStop
            if (distanceToStop < closestEarlierStopDistance) {
              closestEarlierStopDistance = distanceToStop;
            }
          }
        }

        // A bus has likely passed the fromStop if it's closer to a later stop than to the fromStop
        // and the distance to that later stop is relatively small
        if (closestLaterStopDistance < distanceToFromStop &&
            closestLaterStopDistance < closestEarlierStopDistance) {
          hasPassedFromStop = true;
        }

        // Determine the bus status
        String status;
        if (distanceToFromStop <= atStopThreshold) {
          status = "At Stop";
        } else if (hasPassedFromStop) {
          status = "Left Stop";
        } else {
          status = "Yet to Reach";
        }

        // Format distance
        distanceToFromStop = distanceToFromStop * 1.4;
        final String distanceDisplay = distanceToFromStop < 1000
            ? "${distanceToFromStop.toStringAsFixed(0)} m"
            : "${(distanceToFromStop / 1000).toStringAsFixed(2)} km";

        // Calculate ETA dynamically
        String eta = "";
        if (status == "Yet to Reach") {
          final double timeInHours = (distanceToFromStop / 1000) /
              averageSpeed; // Convert distance to km
          final int timeInMinutes = (timeInHours * 60).toInt();
          eta = "$timeInMinutes min";
        }

        // Fetch place name from latitude & longitude
        String currentLocationName =
            await getPlaceName(busLatitude, busLongitude);

        // Add result to the list
        busStatuses.add({
          'busName': bus.name,
          'currentLocation': currentLocationName,
          'distance': distanceDisplay,
          'status': status,
          'eta': eta,
          'available_seat': noOfAvailableSeat
        });
      }

      return busStatuses;
    });
  }

  Future<String> getPlaceName(double lat, double long) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, long);
      print(placemarks);

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        return "${place.subLocality}, ${place.locality}";
      } else {
        return "Unknown Location";
      }
    } catch (e) {
      print("Error getting place name: $e");
      return "Unknown Location";
    }
  }
}
