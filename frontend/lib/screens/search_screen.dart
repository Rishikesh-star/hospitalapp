import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/department.dart';
import '../../models/doctor.dart';
import '../../models/patient.dart';
import '../../models/report.dart';
import '../../services/api_service.dart';
import 'patients/patient_detail_screen.dart';
import 'reports/report_detail_screen.dart';

enum SearchCategory { all, patients, reports, doctors, departments }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();

  SearchCategory _selectedCategory = SearchCategory.all;
  Timer? _debounceTimer;

  List<Patient> _filteredPatients = [];
  List<MedicalReport> _filteredReports = [];
  List<Doctor> _filteredDoctors = [];
  List<Department> _filteredDepartments = [];

  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Recursively checks if ANY field inside a JSON map contains the query string.
  bool _matchesQuery(dynamic data, String query) {
    if (data == null) return false;

    if (data is Map) {
      return data.values.any((value) => _matchesQuery(value, query));
    }

    if (data is List) {
      return data.any((element) => _matchesQuery(element, query));
    }

    return data.toString().toLowerCase().contains(query);
  }

  void _onSearchChanged(String query) {
    // Debounce search requests to avoid unnecessary API calls
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    final cleanQuery = query.trim().toLowerCase();

    if (cleanQuery.isEmpty) {
      setState(() {
        _filteredPatients = [];
        _filteredReports = [];
        _filteredDoctors = [];
        _filteredDepartments = [];
        _hasSearched = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      // Fetch data from all relevant endpoints simultaneously
      final results = await Future.wait([
        _apiService.getPatients(),
        _apiService.getReports(),
        _apiService.getDoctors(),
        _apiService.getDepartments(),
      ]);

      final allPatients = results[0] as List<Patient>;
      final allReports = results[1] as List<MedicalReport>;
      final allDoctors = results[2] as List<Doctor>;
      final allDepartments = results[3] as List<Department>;

      // Perform deep matching on all object properties via toJson()
      final matchedPatients = allPatients
          .where((p) => _matchesQuery(p.toJson(), cleanQuery))
          .toList();

      final matchedReports = allReports
          .where((r) => _matchesQuery(r.toJson(), cleanQuery))
          .toList();

      final matchedDoctors = allDoctors
          .where((d) => _matchesQuery(d.toJson(), cleanQuery))
          .toList();

      final matchedDepartments = allDepartments
          .where((dept) => _matchesQuery(dept.toJson(), cleanQuery))
          .toList();

      if (mounted) {
        setState(() {
          _filteredPatients = matchedPatients;
          _filteredReports = matchedReports;
          _filteredDoctors = matchedDoctors;
          _filteredDepartments = matchedDepartments;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error performing search: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEmptyResult = _hasSearched &&
        _filteredPatients.isEmpty &&
        _filteredReports.isEmpty &&
        _filteredDoctors.isEmpty &&
        _filteredDepartments.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Input Field
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search patients, reports, doctors, departments...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SearchCategory.values.map((category) {
                  final label = category.name[0].toUpperCase() +
                      category.name.substring(1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(label),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategory = category);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Main Results Content Area
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : !_hasSearched
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_rounded,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Search across all fields and categories',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
                  : isEmptyResult
                  ? const Center(
                child: Text(
                  'No matching records found across any field.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView(
                children: [
                  // Patients Category Results
                  if ((_selectedCategory == SearchCategory.all ||
                      _selectedCategory ==
                          SearchCategory.patients) &&
                      _filteredPatients.isNotEmpty) ...[
                    _buildSectionHeader(
                        'Patients (${_filteredPatients.length})'),
                    ..._filteredPatients.map(
                          (patient) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            '${patient.title} ${patient.firstName} ${patient.lastName}',
                          ),
                          subtitle: Text(
                            'Code: ${patient.patientCode ?? "N/A"} | Phone: ${patient.phoneNumber}',
                          ),
                          trailing: const Icon(
                              Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PatientDetailScreen(
                                        patient: patient),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Medical Reports Category Results
                  if ((_selectedCategory == SearchCategory.all ||
                      _selectedCategory ==
                          SearchCategory.reports) &&
                      _filteredReports.isNotEmpty) ...[
                    _buildSectionHeader(
                        'Medical Reports (${_filteredReports.length})'),
                    ..._filteredReports.map(
                          (report) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.assignment),
                          ),
                          title: Text(
                            report.reportNumber.isNotEmpty
                                ? 'Report #${report.reportNumber}'
                                : 'Report ID: ${report.id}',
                          ),
                          subtitle: Text(
                            'Diagnosis: ${report.diagnosis.isNotEmpty ? report.diagnosis : "N/A"}',
                          ),
                          trailing: const Icon(
                              Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ReportDetailScreen(
                                        report: report),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Doctors Category Results
                  if ((_selectedCategory == SearchCategory.all ||
                      _selectedCategory ==
                          SearchCategory.doctors) &&
                      _filteredDoctors.isNotEmpty) ...[
                    _buildSectionHeader(
                        'Doctors (${_filteredDoctors.length})'),
                    ..._filteredDoctors.map(
                          (doctor) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.medical_services),
                          ),
                          title: Text(doctor.fullName),
                          subtitle: Text(
                            'Specialization: ${doctor.specialization} | Code: ${doctor.doctorCode}',
                          ),
                          trailing: const Icon(
                              Icons.chevron_right),
                          onTap: () {
                            // Action for selecting doctor card
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Departments Category Results
                  if ((_selectedCategory == SearchCategory.all ||
                      _selectedCategory ==
                          SearchCategory.departments) &&
                      _filteredDepartments.isNotEmpty) ...[
                    _buildSectionHeader(
                        'Departments (${_filteredDepartments.length})'),
                    ..._filteredDepartments.map(
                          (department) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.business),
                          ),
                          title: Text(department.name),
                          subtitle: Text(
                            department.description.isNotEmpty
                                ? department.description
                                : 'No description provided',
                          ),
                          trailing: const Icon(
                              Icons.chevron_right),
                          onTap: () {
                            // Action for selecting department card
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}