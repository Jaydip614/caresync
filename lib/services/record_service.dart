import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/record_model.dart';

class RecordService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add Record
  Future<void> addRecord({
    required String patientId,
    required String doctorId,
    required String doctorName,
    required String diagnosis,
    required String prescription,
    required String notes,
    String? attachmentUrl,
  }) async {
    final record = RecordModel(
      id: '',
      patientId: patientId,
      doctorId: doctorId,
      doctorName: doctorName,
      diagnosis: diagnosis,
      prescription: prescription,
      notes: notes,
      attachmentUrl: attachmentUrl,
      date: DateTime.now(),
    );
    await _db.collection('records').add(record.toMap());
  }

  // Get Records for Patient
  Stream<List<RecordModel>> getPatientRecords(String patientId) {
    return _db
        .collection('records')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
      final records = snapshot.docs
          .map((doc) => RecordModel.fromMap(doc.data(), doc.id))
          .toList();
      records.sort((a, b) => b.date.compareTo(a.date)); // Descending
      return records;
    });
  }
}
