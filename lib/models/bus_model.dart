import 'package:bus_tracker/models/stop_model.dart';

class Bus {
  final String name;
  final double? currentLatitude;
  final double? currentLongitude;
  List<Stop>? stops;

  Bus({
    required this.name,
    this.currentLatitude,
    this.currentLongitude,
    this.stops,
  });

  factory Bus.fromMap(String name, Map<String, dynamic> data) {
    return Bus(
      name: name,
      currentLatitude: double.tryParse(data['current']['lat'] ?? '') ?? 0.0,
      currentLongitude: double.tryParse(data['current']['long'] ?? '') ?? 0.0,
    );
  }
}
