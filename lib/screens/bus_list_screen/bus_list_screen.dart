import 'package:bus_tracker/data/bus_route_services.dart';
import 'package:bus_tracker/models/bus_model.dart';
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
  List<Map<String, dynamic>> availableBusesWithDistance = [];
  final busRouteServices = BusRoutesService();

  @override
  void initState() {
    _fetchAvailableBus();
    super.initState();
  }

  _fetchAvailableBus() async {
    try {
      final buses = await busRouteServices.fetchBusesBetweenStops(
          widget.fromStop, widget.toStop);

      final busStatuses = await busRouteServices.calculateBusStatusWithETA(
          buses, widget.fromStop);

      setState(() {
        availableBusesWithDistance = busStatuses;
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
        child: Column(
          children: [
            availableBusesWithDistance.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Expanded(
                    child: ListView.builder(
                      itemCount: availableBusesWithDistance.length,
                      itemBuilder: (context, index) {
                        final busData = availableBusesWithDistance[index];
                        final String bus = busData['busName'];
                        final String distance = busData['distance'];
                        final String status = busData['status'];
                        final String eta = busData['eta'];

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.directions_bus, size: 30),
                          title: Text(
                            bus.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            "$status ${status == 'Yet to Reach' ? ' | $distance | ETA: $eta' : ''}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
