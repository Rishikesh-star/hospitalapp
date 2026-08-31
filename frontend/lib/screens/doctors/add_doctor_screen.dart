import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../models/department.dart';
import '../../services/api_service.dart';

class AddDoctorScreen extends StatefulWidget {
  final Doctor? doctorToEdit;

  const AddDoctorScreen({super.key, this.doctorToEdit});

  @override
  State<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Controllers
  final _doctorCodeController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _specializationController = TextEditingController();

  int? _selectedDepartmentId;
  bool _isActive = true;
  bool _isLoading = false;

  List<Department> _departments = [];
  bool _fetchingDepartments = true;

  bool get _isEditing => widget.doctorToEdit != null;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  @override
  void dispose() {
    _doctorCodeController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _loadDepartments() async {
    try {
      final depts = await _apiService.getDepartments();
      setState(() {
        _departments = depts;
        _fetchingDepartments = false;
      });

      // Populate form if editing
      if (_isEditing) {
        final doc = widget.doctorToEdit!;
        _doctorCodeController.text = doc.doctorCode;
        _firstNameController.text = doc.firstName;
        _lastNameController.text = doc.lastName;
        _phoneController.text = doc.phone;
        _emailController.text = doc.email;
        _specializationController.text = doc.specialization;
        _selectedDepartmentId = doc.departmentId;
        _isActive = doc.isActive;
      }
    } catch (e) {
      setState(() => _fetchingDepartments = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading departments: $e')),
        );
      }
    }
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDepartmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a department.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Payload excludes doctor_code when creating a new doctor
    final Map<String, dynamic> doctorPayload = {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'specialization': _specializationController.text.trim(),
      'department': _selectedDepartmentId,
      'is_active': _isActive,
    };

    // Only send doctor_code if updating an existing record
    if (_isEditing && _doctorCodeController.text.isNotEmpty) {
      doctorPayload['doctor_code'] = _doctorCodeController.text.trim();
    }

    try {
      bool success;
      if (_isEditing) {
        success = await _apiService.updateDoctor(
          widget.doctorToEdit!.id!,
          doctorPayload,
        );
      } else {
        success = await _apiService.createDoctor(doctorPayload);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing
                    ? 'Doctor updated successfully!'
                    : 'Doctor added successfully!',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save doctor details.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Doctor' : 'Add New Doctor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 1. Doctor Code (Read-Only)
              TextFormField(
                controller: _doctorCodeController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: _isEditing
                      ? 'Doctor Code'
                      : 'Doctor Code (Auto-generated)',
                  hintText: _isEditing ? null : 'Generated on creation',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  filled: !_isEditing,
                  fillColor: _isEditing ? null : Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 12),

              // 2. First Name
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  prefixIcon: Icon(Icons.person_outlined),
                ),
                validator: (val) =>
                val == null || val.trim().isEmpty ? 'Enter first name' : null,
              ),
              const SizedBox(height: 12),

              // 3. Last Name
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) =>
                val == null || val.trim().isEmpty ? 'Enter last name' : null,
              ),
              const SizedBox(height: 12),

              // 4. Specialization
              TextFormField(
                controller: _specializationController,
                decoration: const InputDecoration(
                  labelText: 'Specialization',
                  prefixIcon: Icon(Icons.medical_services_outlined),
                ),
                validator: (val) =>
                val == null || val.trim().isEmpty ? 'Enter specialization' : null,
              ),
              const SizedBox(height: 12),

              // 5. Department Dropdown
              _fetchingDepartments
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<int>(
                value: _selectedDepartmentId,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.domain_outlined),
                ),
                items: _departments.map((dept) {
                  return DropdownMenuItem<int>(
                    value: dept.id,
                    child: Text(dept.name),
                  );
                }).toList(),
                onChanged: (val) =>
                    setState(() => _selectedDepartmentId = val),
                validator: (val) =>
                val == null ? 'Department selection required' : null,
              ),
              const SizedBox(height: 12),

              // 6. Phone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),

              // 7. Email
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // 8. Active Switch
              SwitchListTile(
                title: const Text('Is Active'),
                value: _isActive,
                onChanged: (val) => setState(() => _isActive = val),
              ),
              const SizedBox(height: 24),

              // 9. Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitData,
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(_isEditing ? 'Update Doctor' : 'Save Doctor'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}