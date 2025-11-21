import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vital_model.dart';

class VitalService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Log Vitals
  Future<void> logVitals({
    required String userId,
    required double weight,
    required double temperature,
    required double bloodPressureSystolic,
    required double bloodPressureDiastolic,
    required int heartRate,
  }) async {
    final vital = VitalModel(
      id: '',
      patientId: userId,
      weight: weight,
      temperature: temperature,
      bloodPressureSystolic: bloodPressureSystolic,
      bloodPressureDiastolic: bloodPressureDiastolic,
      heartRate: heartRate,
      timestamp: DateTime.now(),
    );
    await _db.collection('vitals').add(vital.toMap());
  }

  // Get Vitals for Patient
  Stream<List<VitalModel>> getPatientVitals(String patientId) {
    return _db
        .collection('vitals')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
      final vitals = snapshot.docs
          .map((doc) => VitalModel.fromMap(doc.data(), doc.id))
          .toList();
      vitals.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Descending
      return vitals;
    });
  }
}
