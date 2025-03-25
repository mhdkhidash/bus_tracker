import 'package:bus_tracker/data/bus_route_services.dart';
import 'package:flutter/material.dart';

class BusListScreen extends StatefulWidget {
  const BusListScreen(
      {super.key, required this.fromStop, required this.toStop});

  final String fromStop;
  final String toStop;

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  final busRouteServices = BusRoutesService();
  Stream<List<Map<String, dynamic>>>? busStatusStream;

  @override
  void initState() {
    super.initState();
    _fetchAvailableBus();
  }

  _fetchAvailableBus() async {
    try {
      final buses = await busRouteServices.fetchBusesBetweenStops(
          widget.fromStop, widget.toStop);

      setState(() {
        busStatusStream = busRouteServices.calculateBusStatusWithETAStream(
            buses, widget.fromStop);
      });
    } catch (e) {
      print("Error fetching buses: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text("Available Buses",
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: busStatusStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final availableBusesWithDistance = snapshot.data!;

            if (availableBusesWithDistance.isEmpty) {
              return const Center(
                child: Text("No buses available",
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              );
            }

            return ListView.builder(
              itemCount: availableBusesWithDistance.length,
              itemBuilder: (context, index) {
                final busData = availableBusesWithDistance[index];
                final String bus = busData['busName'];
                final String distance = busData['distance'];
                final String status = busData['status'];
                final String eta = busData['eta'];
                final String currentLocation = busData['currentLocation'];
                final int availableSeat = busData['available_seat'];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExpansionTile(
                    leading: const Icon(Icons.directions_bus, size: 30),
                    title: Text(
                      bus.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      status,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow(Icons.location_on, "Current Location",
                                currentLocation),
                            _infoRow(Icons.timeline, "Distance", distance),
                            if (status == "Yet to Reach")
                              _infoRow(Icons.timer, "ETA", eta),
                            //if (status == "Yet to Reach")
                            _infoRow(Icons.chair, 'Available Seat',
                                availableSeat.toString())
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Text(
            "$label: $value",
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
