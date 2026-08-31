import 'package:flutter/material.dart';
import '../../models/report.dart';
import '../../models/patient.dart';
import '../../models/doctor.dart';
import '../../services/api_service.dart';

class AddReportScreen extends StatefulWidget {
  final Patient? preselectedPatient;
  final MedicalReport? reportToEdit;

  const AddReportScreen({
    super.key,
    this.preselectedPatient,
    this.reportToEdit,
  });

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Form Controllers
  final _reportNumberController = TextEditingController();
  final _visitDateController = TextEditingController();
  final _chiefComplaintController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _createdAtController = TextEditingController();
  final _updatedAtController = TextEditingController();

  // Dynamic Selection Lists & Selected Values
  List<Patient> _patientList = [];
  List<Doctor> _doctorList = [];
  List<dynamic> _visitTypeList = [];

  int? _selectedPatientId;
  int? _selectedDoctorId;
  int? _selectedVisitTypeId;

  bool _isLoadingDropdowns = true;
  bool _isSaving = false;
  bool get _isEditing => widget.reportToEdit != null;

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  Future<void> _loadFormData() async {
    try {
      // Fetch Patients, Doctors, and Visit Types concurrently
      final results = await Future.wait([
        _apiService.getPatients(),
        _apiService.getDoctors(),
        _apiService.getVisitTypes(),
      ]);

      setState(() {
        _patientList = results[0] as List<Patient>;
        _doctorList = results[1] as List<Doctor>;
        _visitTypeList = results[2] as List<dynamic>;
        _isLoadingDropdowns = false;
      });

      // Pre-fill fields if editing an existing report
      if (_isEditing) {
        final report = widget.reportToEdit!;
        _selectedPatientId = report.patientId;
        _selectedDoctorId = report.doctorId;
        _selectedVisitTypeId = report.visitTypeId;

        _reportNumberController.text = report.reportNumber;
        _visitDateController.text = report.visitDate;
        _chiefComplaintController.text = report.chiefComplaint;
        _symptomsController.text = report.symptoms ?? '';
        _diagnosisController.text = report.diagnosis;
        _treatmentController.text = report.treatment ?? '';

        _createdAtController.text = _formatDateTime(report.createdAt);
        _updatedAtController.text = _formatDateTime(report.updatedAt);
      } else {
        // Set default date to today for new reports
        _visitDateController.text =
        DateTime.now().toString().split(' ')[0];
        if (widget.preselectedPatient != null) {
          _selectedPatientId = widget.preselectedPatient!.id;
        }
      }
    } catch (e) {
      setState(() => _isLoadingDropdowns = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dropdown data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _reportNumberController.dispose();
    _visitDateController.dispose();
    _chiefComplaintController.dispose();
    _symptomsController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _createdAtController.dispose();
    _updatedAtController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'N/A';
    final date =
        "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
    final time =
        "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    return "$date $time";
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _visitDateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPatientId == null ||
        _selectedDoctorId == null ||
        _selectedVisitTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Patient, Doctor, and Visit Type.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final reportData = MedicalReport(
        id: widget.reportToEdit?.id,
        // Pass empty string on creation to trigger Django's auto-generation
        reportNumber: _isEditing ? _reportNumberController.text.trim() : '',
        patientId: _selectedPatientId!,
        doctorId: _selectedDoctorId!,
        visitTypeId: _selectedVisitTypeId!,
        visitDate: _visitDateController.text.trim(),
        chiefComplaint: _chiefComplaintController.text.trim(),
        symptoms: _symptomsController.text.trim().isEmpty
            ? null
            : _symptomsController.text.trim(),
        diagnosis: _diagnosisController.text.trim(),
        treatment: _treatmentController.text.trim().isEmpty
            ? null
            : _treatmentController.text.trim(),
      );

      if (_isEditing) {
        await _apiService.updateMedicalReport(reportData);
      } else {
        await _apiService.createMedicalReport(reportData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Report updated successfully!'
                  : 'Report created successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Medical Report' : 'Add Medical Report'),
      ),
      body: _isLoadingDropdowns
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Patient Selection
              if (widget.preselectedPatient != null)
                Card(
                  color: Colors.blue.shade50,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading:
                    const Icon(Icons.person, color: Colors.blue),
                    title: Text(
                      '${widget.preselectedPatient!.firstName} ${widget.preselectedPatient!.lastName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Patient Code: ${widget.preselectedPatient!.patientCode}',
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<int>(
                    value: _selectedPatientId,
                    decoration: const InputDecoration(
                      labelText: 'Select Patient',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: _patientList.map((patient) {
                      return DropdownMenuItem<int>(
                        value: patient.id,
                        child: Text(
                          '${patient.firstName} ${patient.lastName} (${patient.patientCode ?? "N/A"})',
                        ),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setState(() => _selectedPatientId = val),
                    validator: (val) => val == null
                        ? 'Patient selection required'
                        : null,
                  ),
                ),

              // 2. Report Number Field (Read-Only)
              TextFormField(
                controller: _reportNumberController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: _isEditing
                      ? 'Report Number'
                      : 'Report Number (Auto-generated)',
                  hintText:
                  _isEditing ? null : 'Generated on creation',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.numbers),
                  filled: !_isEditing,
                  fillColor:
                  _isEditing ? null : Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Doctor Dropdown
              DropdownButtonFormField<int>(
                value: _selectedDoctorId,
                decoration: const InputDecoration(
                  labelText: 'Select Doctor',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services),
                ),
                items: _doctorList.map((Doctor doc) {
                  return DropdownMenuItem<int>(
                    value: doc.id,
                    child: Text(
                      doc.fullName.isNotEmpty
                          ? doc.fullName
                          : 'Doctor #${doc.id}',
                    ),
                  );
                }).toList(),
                onChanged: (val) =>
                    setState(() => _selectedDoctorId = val),
                validator: (val) =>
                val == null ? 'Doctor selection required' : null,
              ),
              const SizedBox(height: 12),

              // 4. Visit Type Dropdown
              DropdownButtonFormField<int>(
                value: _selectedVisitTypeId,
                decoration: const InputDecoration(
                  labelText: 'Select Visit Type',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _visitTypeList.map((vt) {
                  int? id;
                  String typeName = '';

                  if (vt is Map) {
                    id = vt['id'];
                    typeName = vt['name'] ??
                        vt['type_name'] ??
                        'Type #$id';
                  } else {
                    id = vt.id;
                    typeName = vt.name ?? 'Type #$id';
                  }

                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text(typeName),
                  );
                }).toList(),
                onChanged: (val) =>
                    setState(() => _selectedVisitTypeId = val),
                validator: (val) => val == null
                    ? 'Visit type selection required'
                    : null,
              ),
              const SizedBox(height: 12),

              // 5. Visit Date Picker
              TextFormField(
                controller: _visitDateController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: const InputDecoration(
                  labelText: 'Visit Date (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Enter visit date'
                    : null,
              ),
              const SizedBox(height: 12),

              // 6. Chief Complaint
              TextFormField(
                controller: _chiefComplaintController,
                decoration: const InputDecoration(
                  labelText: 'Chief Complaint',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Enter chief complaint'
                    : null,
              ),
              const SizedBox(height: 12),

              // 7. Symptoms
              TextFormField(
                controller: _symptomsController,
                decoration: const InputDecoration(
                  labelText: 'Symptoms (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // 8. Diagnosis
              TextFormField(
                controller: _diagnosisController,
                decoration: const InputDecoration(
                  labelText: 'Diagnosis',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Enter diagnosis'
                    : null,
              ),
              const SizedBox(height: 12),

              // 9. Treatment
              TextFormField(
                controller: _treatmentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Treatment (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // 10. Read-only Timestamps (Editing Mode Only)
              if (_isEditing) ...[
                TextFormField(
                  controller: _createdAtController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Created At',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _updatedAtController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Last Updated',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.update),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 12),

              // 11. Save Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveReport,
                  icon: _isSaving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(_isEditing ? Icons.update : Icons.save),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_isEditing
                        ? 'Update Medical Report'
                        : 'Save Medical Report'),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}