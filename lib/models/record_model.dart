import 'package:cloud_firestore/cloud_firestore.dart';

class RecordModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String diagnosis;
  final String prescription;
  final String notes;
  final String? attachmentUrl;
  final DateTime date;

  RecordModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.diagnosis,
    required this.prescription,
    required this.notes,
    this.attachmentUrl,
    required this.date,
  });

  factory RecordModel.fromMap(Map<String, dynamic> data, String id) {
    return RecordModel(
      id: id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      doctorName: data['doctorName'] ?? '',
      diagnosis: data['diagnosis'] ?? '',
      prescription: data['prescription'] ?? '',
      notes: data['notes'] ?? '',
      attachmentUrl: data['attachmentUrl'],
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'diagnosis': diagnosis,
      'prescription': prescription,
      'notes': notes,
      'attachmentUrl': attachmentUrl,
      'date': Timestamp.fromDate(date),
    };
  }
}
