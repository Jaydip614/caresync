import 'package:cloud_firestore/cloud_firestore.dart';

class VitalModel {
  final String id;
  final String patientId;
  final double weight;
  final double temperature;
  final double bloodPressureSystolic;
  final double bloodPressureDiastolic;
  final int heartRate;
  final DateTime timestamp;

  VitalModel({
    required this.id,
    required this.patientId,
    required this.weight,
    required this.temperature,
    required this.bloodPressureSystolic,
    required this.bloodPressureDiastolic,
    required this.heartRate,
    required this.timestamp,
  });

  factory VitalModel.fromMap(Map<String, dynamic> data, String id) {
    return VitalModel(
      id: id,
      patientId: data['patientId'] ?? '',
      weight: (data['weight'] ?? 0).toDouble(),
      temperature: (data['temperature'] ?? 0).toDouble(),
      bloodPressureSystolic: (data['bloodPressureSystolic'] ?? 0).toDouble(),
      bloodPressureDiastolic: (data['bloodPressureDiastolic'] ?? 0).toDouble(),
      heartRate: (data['heartRate'] ?? 0).toInt(),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'weight': weight,
      'temperature': temperature,
      'bloodPressureSystolic': bloodPressureSystolic,
      'bloodPressureDiastolic': bloodPressureDiastolic,
      'heartRate': heartRate,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
