import 'package:flutter/material.dart';
import '../../models/report.dart';

class ReportDetailScreen extends StatelessWidget {
  final MedicalReport report;

  const ReportDetailScreen({super.key, required this.report});

  // Helper method to format DateTime safely
  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final String reportTitle = report.reportNumber.isNotEmpty
        ? 'Report: ${report.reportNumber}'
        : 'Medical Report #${report.id ?? 'N/A'}';

    return Scaffold(
      appBar: AppBar(
        title: Text(reportTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Profile / Summary Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(
                        Icons.assignment_outlined,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reportTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Visit Date: ${report.visitDate.isNotEmpty ? report.visitDate : 'N/A'}',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Consultation Metadata
            const Text(
              'Consultation References',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Patient ID'),
                    subtitle: Text(report.patientId?.toString() ?? 'N/A'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.medical_services_outlined),
                    title: const Text('Doctor ID'),
                    subtitle: Text(report.doctorId?.toString() ?? 'N/A'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Visit Type ID'),
                    subtitle: Text(report.visitTypeId?.toString() ?? 'N/A'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Clinical Details & Diagnosis
            const Text(
              'Clinical Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.note_alt_outlined),
                    title: const Text('Chief Complaint'),
                    subtitle: Text(
                      report.chiefComplaint.isNotEmpty
                          ? report.chiefComplaint
                          : 'N/A',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sick_outlined),
                    title: const Text('Symptoms'),
                    subtitle: Text(
                      (report.symptoms != null && report.symptoms!.isNotEmpty)
                          ? report.symptoms!
                          : 'None reported',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.health_and_safety_outlined),
                    title: const Text('Diagnosis'),
                    subtitle: Text(
                      report.diagnosis.isNotEmpty
                          ? report.diagnosis
                          : 'No diagnosis recorded',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Treatment Plan
            const Text(
              'Treatment Plan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.medication_outlined),
                    title: const Text('Treatment / Plan'),
                    subtitle: Text(
                      (report.treatment != null && report.treatment!.isNotEmpty)
                          ? report.treatment!
                          : 'No treatment specified',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // System Timestamps
            const Text(
              'Record Logs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Created At'),
                    subtitle: Text(_formatDateTime(report.createdAt)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.update),
                    title: const Text('Last Updated'),
                    subtitle: Text(_formatDateTime(report.updatedAt)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}