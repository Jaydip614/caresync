import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/record_model.dart';
import '../services/record_service.dart';
import 'add_record_screen.dart';

class PatientRecordsScreen extends StatelessWidget {
  final String patientId;
  final bool isDoctor;

  const PatientRecordsScreen({super.key, required this.patientId, this.isDoctor = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Medical Records', style: theme.appBarTheme.titleTextStyle),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: StreamBuilder<List<RecordModel>>(
        stream: context.read<RecordService>().getPatientRecords(patientId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error loading records'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final records = snapshot.data ?? [];
          
          if (records.isEmpty) {
            return Center(child: Text('No records found', style: TextStyle(color: Colors.grey[600])));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: theme.cardTheme.color,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.all(16.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple.shade50,
                    child: Icon(Icons.description, color: Colors.purple.shade700),
                  ),
                  title: Text(
                    record.diagnosis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      record.date.toString().split(' ')[0],
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(context, 'Doctor', 'Dr. ${record.doctorName}'),
                          const SizedBox(height: 8),
                          _buildDetailRow(context, 'Prescription', record.prescription),
                          const SizedBox(height: 8),
                          _buildDetailRow(context, 'Notes', record.notes),
                          if (record.attachmentUrl != null) ...[
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Implement view attachment
                              },
                              icon: const Icon(Icons.attachment),
                              label: const Text('View Attachment'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: isDoctor ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddRecordScreen(patientId: patientId),
            ),
          );
        },
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add),
      ) : null,
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color ?? Colors.black87)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }
}
