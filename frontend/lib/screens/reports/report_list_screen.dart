import 'package:flutter/material.dart';
import '../../models/report.dart';
import '../../services/api_service.dart';
import 'add_report_screen.dart'; // 1. IMPORT ADD_REPORT_SCREEN

class ReportListScreen extends StatefulWidget {
  const ReportListScreen({super.key});

  @override
  State<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends State<ReportListScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<MedicalReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    setState(() {
      _reportsFuture = _apiService.getReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: FutureBuilder<List<MedicalReport>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error loading reports: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No reports available.'));
          }

          final reports = snapshot.data!;
          return ListView.builder(
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.assignment),
                  ),
                  title: Text('Report #${report.reportNumber.isNotEmpty ? report.reportNumber : report.id}'),
                  subtitle: Text('Diagnosis: ${report.diagnosis}'),
                  trailing: const Icon(Icons.chevron_right),

                  // 2. OPEN REPORT FOR EDITING
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddReportScreen(reportToEdit: report),
                      ),
                    );
                    if (updated == true) {
                      _loadReports(); // Refresh when modified
                    }
                  },
                ),
              );
            },
          );
        },
      ),

      // 3. FLOATING ACTION BUTTON (BOTTOM RIGHT)
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddReportScreen(),
            ),
          );
          if (added == true) {
            _loadReports(); // Refresh when a new report is saved
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}