import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bus_model.dart';

class BusService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all buses and map them to Bus model
  Future<List<Bus>> fetchBuses() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('bus').get();

      // Map each document into a Bus object
      return snapshot.docs.map((doc) {
        return Bus.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching buses: $e');
      return [];
    }
  }
}
