import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';

class DoctorAppointmentsScreen extends StatelessWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Upcoming Appointments', style: theme.appBarTheme.titleTextStyle),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: context.read<AppointmentService>().getDoctorAppointments(user!.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error loading appointments'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final appointments = snapshot.data ?? [];
          
          if (appointments.isEmpty) {
            return Center(child: Text('No appointments found', style: TextStyle(color: Colors.grey[600])));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appt = appointments[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: theme.cardTheme.color,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.all(16.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade50,
                    child: Text(
                      appt.patientName.substring(0, 1).toUpperCase(),
                      style: TextStyle(color: Colors.indigo.shade700, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    appt.patientName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      '${appt.dateTime.toString().split(' ')[0]} at ${appt.dateTime.toString().split(' ')[1].substring(0, 5)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: appt.status == 'confirmed' ? Colors.green.shade50 : 
                             appt.status == 'completed' ? Colors.blue.shade50 :
                             appt.status == 'cancelled' ? Colors.red.shade50 : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      appt.status.toUpperCase(),
                      style: TextStyle(
                        color: appt.status == 'confirmed' ? Colors.green : 
                               appt.status == 'completed' ? Colors.blue :
                               appt.status == 'cancelled' ? Colors.red : Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color ?? Colors.black87)),
                          Text(appt.notes ?? 'No notes provided', style: TextStyle(color: Colors.grey[700])),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (appt.status == 'pending')
                                ElevatedButton(
                                  onPressed: () async {
                                    await context.read<AppointmentService>().updateStatus(appt.id, 'confirmed');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Confirm'),
                                ),
                              const SizedBox(width: 10),
                              if (appt.status == 'confirmed')
                                ElevatedButton(
                                  onPressed: () async {
                                    await context.read<AppointmentService>().updateStatus(appt.id, 'completed');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Complete'),
                                ),
                              const SizedBox(width: 10),
                              if (appt.status != 'cancelled' && appt.status != 'completed')
                                OutlinedButton(
                                  onPressed: () async {
                                    await context.read<AppointmentService>().updateStatus(appt.id, 'cancelled');
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Cancel'),
                                ),
                            ],
                          )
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
    );
  }
}
