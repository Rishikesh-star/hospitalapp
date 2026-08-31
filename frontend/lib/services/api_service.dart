import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import '../models/doctor.dart';
import '../models/department.dart';
import '../models/report.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, 127.0.0.1 for Web/Desktop/iOS Simulator
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // ================= DASHBOARD SUMMARY =================

  /// Fetches total patient, report, doctor, and department counts in parallel
  static Future<Map<String, dynamic>> fetchDashboardSummary() async {
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/patients/count/')),
        http.get(Uri.parse('$baseUrl/reports/count/')),
        http.get(Uri.parse('$baseUrl/doctors/count/')),
        http.get(Uri.parse('$baseUrl/departments/count/')),
      ]);

      print('Patients Count Status: ${results[0].statusCode} | Body: ${results[0].body}');
      print('Reports Count Status:  ${results[1].statusCode} | Body: ${results[1].body}');
      print('Doctors Count Status:  ${results[2].statusCode} | Body: ${results[2].body}');
      print('Depts Count Status:    ${results[3].statusCode} | Body: ${results[3].body}');

      if (results.every((res) => res.statusCode == 200)) {
        final patientData = jsonDecode(results[0].body);
        final reportData = jsonDecode(results[1].body);
        final doctorData = jsonDecode(results[2].body);
        final deptData = jsonDecode(results[3].body);

        return {
          'total_patients': patientData['total_patients'] ?? 0,
          'total_reports': reportData['total_reports'] ?? 0,
          'total_doctors': doctorData['total_doctors'] ?? 0,
          'total_departments': deptData['total_departments'] ?? 0,
        };
      } else {
        throw Exception(
          'One or more count requests failed: '
              'P:${results[0].statusCode}, R:${results[1].statusCode}, '
              'D:${results[2].statusCode}, Dep:${results[3].statusCode}',
        );
      }
    } catch (e) {
      print('Dashboard Summary Exception: $e');
      rethrow;
    }
  }

  // ================= PATIENTS =================

  Future<List<Patient>> getPatients() async {
    final response = await http.get(Uri.parse('$baseUrl/patients/'));

    if (response.statusCode == 200) {
      final dynamic decodedData = jsonDecode(response.body);
      List<dynamic> patientList;

      if (decodedData is Map<String, dynamic> && decodedData.containsKey('results')) {
        patientList = decodedData['results'];
      } else if (decodedData is List) {
        patientList = decodedData;
      } else {
        return [];
      }

      return patientList.map((json) => Patient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load patients (${response.statusCode})');
    }
  }

  Future<bool> createPatient(Patient patient) async {
    final response = await http.post(
      Uri.parse('$baseUrl/patients/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(patient.toJson()),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  Future<bool> updatePatient(Patient patient) async {
    if (patient.id == null) {
      throw Exception('Cannot update patient without an ID');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/patients/${patient.id}/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(patient.toJson()),
    );

    return response.statusCode == 200;
  }

  // ================= DOCTORS =================

  Future<List<Doctor>> getDoctors() async {
    final response = await http.get(Uri.parse('$baseUrl/doctors/'));

    if (response.statusCode == 200) {
      final dynamic decodedData = jsonDecode(response.body);
      List<dynamic> doctorList;

      if (decodedData is Map<String, dynamic> && decodedData.containsKey('results')) {
        doctorList = decodedData['results'];
      } else if (decodedData is List) {
        doctorList = decodedData;
      } else {
        return [];
      }

      return doctorList.map((json) => Doctor.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load doctors (${response.statusCode})');
    }
  }

  Future<bool> createDoctor(Map<String, dynamic> doctorData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/doctors/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(doctorData),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  Future<bool> updateDoctor(int id, Map<String, dynamic> doctorData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/doctors/$id/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(doctorData),
    );
    return response.statusCode == 200;
  }

  // ================= DEPARTMENTS =================

  Future<List<Department>> getDepartments() async {
    final response = await http.get(Uri.parse('$baseUrl/departments/'));

    if (response.statusCode == 200) {
      final dynamic decodedData = jsonDecode(response.body);
      List<dynamic> deptList;

      if (decodedData is Map<String, dynamic> && decodedData.containsKey('results')) {
        deptList = decodedData['results'];
      } else if (decodedData is List) {
        deptList = decodedData;
      } else {
        return [];
      }

      return deptList.map((json) => Department.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load departments (${response.statusCode})');
    }
  }

  Future<bool> createDepartment(Map<String, dynamic> departmentData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/departments/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(departmentData),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  Future<bool> updateDepartment(int id, Map<String, dynamic> departmentData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/departments/$id/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(departmentData),
    );
    return response.statusCode == 200;
  }

  // ================= VISIT TYPES =================

  Future<List<dynamic>> getVisitTypes() async {
    final response = await http.get(Uri.parse('$baseUrl/visit-types/'));

    if (response.statusCode == 200) {
      final dynamic decodedData = jsonDecode(response.body);
      if (decodedData is Map<String, dynamic> && decodedData.containsKey('results')) {
        return decodedData['results'];
      }
      return decodedData as List<dynamic>;
    } else {
      throw Exception('Failed to load visit types (${response.statusCode})');
    }
  }

  Future<bool> createVisitType(Map<String, dynamic> visitTypeData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/visit-types/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(visitTypeData),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  Future<bool> updateVisitType(int id, Map<String, dynamic> visitTypeData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/visit-types/$id/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(visitTypeData),
    );
    return response.statusCode == 200;
  }

  // ================= REPORTS =================

  Future<List<MedicalReport>> getReports() async {
    final response = await http.get(Uri.parse('$baseUrl/reports/'));

    if (response.statusCode == 200) {
      final dynamic decodedData = jsonDecode(response.body);
      List<dynamic> reportList;

      if (decodedData is Map<String, dynamic> && decodedData.containsKey('results')) {
        reportList = decodedData['results'];
      } else if (decodedData is List) {
        reportList = decodedData;
      } else {
        return [];
      }

      return reportList.map((json) => MedicalReport.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load reports (${response.statusCode})');
    }
  }

  /// Updated createReport method with explicit debugging and error reporting
  Future<bool> createReport(MedicalReport report) async {
    // If your Django URL is route('medical-reports/'), update string below to '$baseUrl/medical-reports/'
    final url = Uri.parse('$baseUrl/reports/');
    final payload = jsonEncode(report.toJson());

    print('Sending POST Request to: $url');
    print('Payload: $payload');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: payload,
    );

    print('Create Report Status Code: ${response.statusCode}');
    print('Create Report Response Body: ${response.body}');

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    } else {
      // Throwing detailed error so SnackBar shows exact Django validation issue
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  Future<bool> createMedicalReport(MedicalReport report) async {
    return await createReport(report);
  }

  Future<bool> updateMedicalReport(MedicalReport report) async {
    if (report.id == null) {
      throw Exception('Cannot update report without an ID');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/reports/${report.id}/'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(report.toJson()),
    );

    print('Update Report Status Code: ${response.statusCode}');
    print('Update Report Response Body: ${response.body}');

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }
}