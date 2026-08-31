import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../services/api_service.dart';

class DoctorDetailScreen extends StatefulWidget {
  final Doctor doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  final ApiService _apiService = ApiService();
  late bool _isActive;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _isActive = widget.doctor.isActive;
  }

  // Method to update doctor's status on backend
  Future<void> _toggleStatus(bool newValue) async {
    if (widget.doctor.id == null) return;

    setState(() {
      _isUpdating = true;
    });

    final payload = {
      'doctor_code': widget.doctor.doctorCode,
      'first_name': widget.doctor.firstName,
      'last_name': widget.doctor.lastName,
      'specialization': widget.doctor.specialization,
      'phone': widget.doctor.phone,
      'email': widget.doctor.email,
      'is_active': newValue,
      if (widget.doctor.departmentId != null)
        'department': widget.doctor.departmentId,
    };

    try {
      final success = await _apiService.updateDoctor(
        widget.doctor.id!,
        payload,
      );

      if (mounted) {
        if (success) {
          setState(() {
            _isActive = newValue;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Status updated to ${_isActive ? "Active" : "Inactive"}',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update status'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doctor.fullName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Profile Card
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
                      child: Text(
                        widget.doctor.firstName.isNotEmpty
                            ? widget.doctor.firstName[0].toUpperCase()
                            : 'D',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.doctor.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Doctor Code: ${widget.doctor.doctorCode}',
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

            // Professional Information
            const Text(
              'Professional Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.medical_services_outlined),
                    title: const Text('Specialization'),
                    subtitle: Text(
                      widget.doctor.specialization.isNotEmpty
                          ? widget.doctor.specialization
                          : 'General',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.domain_outlined),
                    title: const Text('Department'),
                    subtitle: Text(
                      widget.doctor.departmentName ??
                          'Department ID: ${widget.doctor.departmentId}',
                    ),
                  ),
                  const Divider(height: 1),

                  // Editable Status Switch
                  SwitchListTile(
                    secondary: _isUpdating
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Icon(
                      _isActive
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      color: _isActive ? Colors.green : Colors.red,
                    ),
                    title: const Text('Status'),
                    subtitle: Text(_isActive ? 'Active' : 'Inactive'),
                    value: _isActive,
                    onChanged: _isUpdating ? null : (val) => _toggleStatus(val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Contact Information
            const Text(
              'Contact Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Phone Number'),
                    subtitle: Text(
                      widget.doctor.phone.isNotEmpty
                          ? widget.doctor.phone
                          : 'N/A',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email Address'),
                    subtitle: Text(
                      widget.doctor.email.isNotEmpty
                          ? widget.doctor.email
                          : 'N/A',
                    ),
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