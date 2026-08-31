import 'package:flutter/material.dart';
import '../../models/visit_type.dart';
import '../../services/api_service.dart';

class AddVisitTypeScreen extends StatefulWidget {
  const AddVisitTypeScreen({super.key});

  @override
  State<AddVisitTypeScreen> createState() => _AddVisitTypeScreenState();
}

class _AddVisitTypeScreenState extends State<AddVisitTypeScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Text Controller
  final _nameController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final newVisitType = VisitType(
      name: _nameController.text.trim(),
    );

    try {
      final success = await _apiService.createVisitType(newVisitType.toJson());
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Visit Type added successfully!')),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to add visit type.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Visit Type')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Visit Type Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Visit Type Name (e.g., OPD, Follow-up)',
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (val) =>
                val == null || val.trim().isEmpty ? 'Enter visit type name' : null,
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitData,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Visit Type', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}