class Stop {
  final String name;
  final double? latitude;
  final double? longitude;
  final int stopNo;

  Stop({
    required this.name,
    this.latitude,
    this.longitude,
    required this.stopNo,
  });

  factory Stop.fromMap(String name, Map<String, dynamic> data) {
    return Stop(
      name: name,
      latitude: double.tryParse(data['lat']) ?? 0.0,
      longitude: double.tryParse(data['long']) ?? 0.0,
      stopNo: data['Stop no'] ?? 0,
    );
  }
}
