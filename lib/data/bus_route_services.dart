import 'package:cloud_firestore/cloud_firestore.dart';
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

  Future<List<Map<String, dynamic>>> calculateBusStatusWithETA(
      List<Bus> buses, String fromStop,
      {double averageSpeed = 30.0}) async {
    List<Map<String, dynamic>> busStatuses = [];

    for (var bus in buses) {
      if (bus.stops == null || bus.stops!.isEmpty) continue;

      // Find the `fromStop` details
      final fromStopDetails = bus.stops!.firstWhere(
        (stop) => stop.name == fromStop,
        orElse: () => Stop(
          name: '',
          latitude: 0.0,
          longitude: 0.0,
          stopNo: -1,
        ),
      );

      if (fromStopDetails.stopNo == -1) {
        print('FromStop not found for bus: ${bus.name}');
        continue;
      }

      // Calculate distance from the bus's current location to the `fromStop`
      final distance = Geolocator.distanceBetween(
        bus.currentLatitude ?? 0.0,
        bus.currentLongitude ?? 0.0,
        fromStopDetails.latitude ?? 0.0,
        fromStopDetails.longitude ?? 0.0,
      );

      String status;
      if (distance <= 5) {
        status = "At Stop";
      } else if (bus.currentLatitude == null ||
          bus.currentLongitude == null ||
          bus.stops!.any((stop) =>
              stop.stopNo > fromStopDetails.stopNo &&
              stop.latitude == bus.currentLatitude &&
              stop.longitude == bus.currentLongitude)) {
        status = "Left Stop";
      } else {
        status = "Yet to Reach";
      }

      // Format the distance
      final distanceDisplay = distance < 1000
          ? "${distance.toStringAsFixed(0)} m"
          : "${(distance / 1000).toStringAsFixed(2)} km";

      // Calculate ETA if "Yet to Reach"
      String eta = "";
      if (status == "Yet to Reach") {
        final speed = averageSpeed; // Use currentSpeed if available
        final timeInHours = (distance / 1000) / speed; // Convert distance to km
        final timeInMinutes = (timeInHours * 60).toInt();

        eta = "$timeInMinutes min";
      }

      // Add the result for the bus
      busStatuses.add({
        'busName': bus.name,
        'distance': distanceDisplay,
        'status': status,
        'eta': eta, // Add ETA here
      });
    }

    return busStatuses;
  }
}
