import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/appointment_service.dart';
import '../services/user_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedDoctorId;
  String? selectedDoctorName;
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String reason = '';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Book Appointment', style: theme.appBarTheme.titleTextStyle),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: theme.cardTheme.color,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select Doctor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87)),
                  const SizedBox(height: 8),
                  FutureBuilder<List<UserModel>>(
                    future: context.read<UserService>().getDoctors(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      
                      final doctors = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          filled: true,
                          fillColor: theme.cardTheme.color,
                        ),
                        dropdownColor: theme.cardTheme.color,
                        value: selectedDoctorId,
                        items: doctors.map((doc) {
                          return DropdownMenuItem(
                            value: doc.uid,
                            child: Text(doc.name ?? 'Dr. Unknown', style: TextStyle(color: theme.textTheme.bodyMedium?.color ?? Colors.black87)),
                            onTap: () => selectedDoctorName = doc.name,
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => selectedDoctorId = val),
                        validator: (val) => val == null ? 'Please select a doctor' : null,
                        hint: Text('Choose a doctor', style: TextStyle(color: Colors.grey[600])),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Date & Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                              builder: (context, child) {
                                return Theme(
                                  data: theme.copyWith(
                                    colorScheme: theme.colorScheme.copyWith(
                                      primary: theme.primaryColor,
                                      onPrimary: theme.colorScheme.surface,
                                      surface: theme.cardTheme.color,
                                      onSurface: theme.textTheme.bodyMedium?.color,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (date != null) setState(() => selectedDate = date);
                          },
                          icon: Icon(Icons.calendar_today, color: theme.primaryColor),
                          label: Text(
                            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                            style: TextStyle(color: theme.textTheme.bodyMedium?.color ?? Colors.black87),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: selectedTime,
                              builder: (context, child) {
                                return Theme(
                                  data: theme.copyWith(
                                    colorScheme: theme.colorScheme.copyWith(
                                      primary: theme.primaryColor,
                                      onPrimary: theme.colorScheme.surface,
                                      surface: theme.cardTheme.color,
                                      onSurface: theme.textTheme.bodyMedium?.color,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (time != null) setState(() => selectedTime = time);
                          },
                          icon: Icon(Icons.access_time, color: theme.primaryColor),
                          label: Text(
                            selectedTime.format(context),
                            style: TextStyle(color: theme.textTheme.bodyMedium?.color ?? Colors.black87),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Reason for Visit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87)),
                  const SizedBox(height: 8),
                  TextFormField(
                    decoration: InputDecoration(
                      hintText: 'Describe your symptoms...',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: theme.cardTheme.color,
                    ),
                    maxLines: 3,
                    onChanged: (val) => reason = val,
                    validator: (val) => val!.isEmpty ? 'Please enter a reason' : null,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => isLoading = true);
                          
                          final appointmentDate = DateTime(
                            selectedDate.year,
                            selectedDate.month,
                            selectedDate.day,
                            selectedTime.hour,
                            selectedTime.minute,
                          );

                          await context.read<AppointmentService>().bookAppointment(
                            patientId: user!.uid,
                            patientName: user.name ?? 'Patient',
                            doctorId: selectedDoctorId!,
                            doctorName: selectedDoctorName!,
                            date: appointmentDate,
                            reason: reason,
                          );

                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Appointment booked successfully!')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                      child: isLoading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text('CONFIRM BOOKING', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
