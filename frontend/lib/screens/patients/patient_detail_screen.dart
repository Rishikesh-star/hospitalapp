import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../reports/add_report_screen.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  // Helper method to format DateTime safely
  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    // Construct full name with optional middle name handling
    final String middle = (patient.middleName != null && patient.middleName!.isNotEmpty)
        ? "${patient.middleName} "
        : "";
    final String fullName =
        '${patient.title.toUpperCase()} ${patient.firstName} $middle${patient.lastName}';

    return Scaffold(
      appBar: AppBar(
        title: Text(fullName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Profile Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        patient.firstName.isNotEmpty ? patient.firstName[0].toUpperCase() : 'P',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Patient Code: ${patient.patientCode}',
                            style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Personal Information
            const Text('Personal Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: const Text('Date of Birth'),
                    subtitle: Text(patient.dateOfBirth.isNotEmpty ? patient.dateOfBirth : 'N/A'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Gender'),
                    subtitle: Text(patient.gender.toUpperCase()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.bloodtype_outlined, color: Colors.red),
                    title: const Text('Blood Group'),
                    subtitle: Text((patient.bloodGroup != null && patient.bloodGroup!.isNotEmpty)
                        ? patient.bloodGroup!
                        : 'Not Specified'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Contact Information
            const Text('Contact Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Phone Number'),
                    subtitle: Text(patient.phoneNumber.isNotEmpty ? patient.phoneNumber : 'N/A'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Address'),
                    subtitle: Text(patient.address.isNotEmpty ? patient.address : 'N/A'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Emergency Contact
            const Text('Emergency Contact', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.contact_phone_outlined),
                    title: const Text('Contact Name'),
                    subtitle: Text((patient.emergencyContactName != null && patient.emergencyContactName!.isNotEmpty)
                        ? patient.emergencyContactName!
                        : 'N/A'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_in_talk_outlined),
                    title: const Text('Contact Phone'),
                    subtitle: Text((patient.emergencyContactPhone != null && patient.emergencyContactPhone!.isNotEmpty)
                        ? patient.emergencyContactPhone!
                        : 'N/A'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // System Timestamps
            const Text('Record Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Created At'),
                    subtitle: Text(_formatDateTime(patient.createdAt)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.update),
                    title: const Text('Last Updated'),
                    subtitle: Text(_formatDateTime(patient.updatedAt)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddReportScreen(preselectedPatient: patient),
                    ),
                  );
                },
                icon: const Icon(Icons.post_add),
                label: const Text('Add Medical Report', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}