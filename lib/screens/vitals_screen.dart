import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/vital_model.dart';
import '../services/vital_service.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  final _formKey = GlobalKey<FormState>();

  double? weight;
  double? temperature;
  double? bloodPressureSystolic;
  double? bloodPressureDiastolic;
  int? heartRate;

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Health Vitals', style: theme.appBarTheme.titleTextStyle),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<VitalModel>>(
              stream: context.read<VitalService>().getPatientVitals(user!.uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final vitals = snapshot.data!;
                if (vitals.isEmpty) return Center(child: Text('No vitals logged yet', style: TextStyle(color: Colors.grey[600])));

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: vitals.length,
                  itemBuilder: (context, index) {
                    final vital = vitals[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 16.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: theme.cardTheme.color,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vital.timestamp.toString().split('.')[0],
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildVitalItem(Icons.monitor_weight, '${vital.weight} kg', Colors.blue, theme),
                                _buildVitalItem(Icons.thermostat, '${vital.temperature}°C', Colors.orange, theme),
                                _buildVitalItem(Icons.favorite, '${vital.heartRate} bpm', Colors.red, theme),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                'BP: ${vital.bloodPressureSystolic}/${vital.bloodPressureDiastolic}',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleMedium?.color ?? Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddVitalDialog(context, user.uid, theme),
        label: const Text('Log Vitals'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildVitalItem(IconData icon, String value, Color color, ThemeData theme) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color ?? Colors.black87)),
      ],
    );
  }

  void _showAddVitalDialog(BuildContext context, String userId, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log New Vitals', style: TextStyle(color: theme.textTheme.titleLarge?.color ?? Colors.black87)),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Weight (kg)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: theme.cardTheme.color,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => weight = double.tryParse(val),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Temperature (°C)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: theme.cardTheme.color,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => temperature = double.tryParse(val),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Heart Rate (bpm)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: theme.cardTheme.color,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => heartRate = int.tryParse(val),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Systolic BP',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: theme.cardTheme.color,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) => bloodPressureSystolic = double.tryParse(val),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Diastolic BP',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: theme.cardTheme.color,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) => bloodPressureDiastolic = double.tryParse(val),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                await context.read<VitalService>().logVitals(
                  userId: userId,
                  weight: weight ?? 0,
                  temperature: temperature ?? 0,
                  bloodPressureSystolic: bloodPressureSystolic ?? 0,
                  bloodPressureDiastolic: bloodPressureDiastolic ?? 0,
                  heartRate: heartRate ?? 0,
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
