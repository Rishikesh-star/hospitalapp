import 'package:flutter/material.dart';
import '../../models/department.dart';
import '../../services/api_service.dart';
import 'add_department_screen.dart';
import 'department_detail_screen.dart';

class DepartmentListScreen extends StatefulWidget {
  const DepartmentListScreen({super.key});

  @override
  State<DepartmentListScreen> createState() => _DepartmentListScreenState();
}

class _DepartmentListScreenState extends State<DepartmentListScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Department>> _departmentsFuture;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  void _loadDepartments() {
    setState(() {
      _departmentsFuture = _apiService.getDepartments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Departments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDepartments,
          )
        ],
      ),
      body: FutureBuilder<List<Department>>(
        future: _departmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error loading departments: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No departments found. Add one!'));
          }

          final departments = snapshot.data!;
          return ListView.builder(
            itemCount: departments.length,
            itemBuilder: (context, index) {
              final department = departments[index];

              final descriptionDisplay = department.description.isNotEmpty
                  ? department.description
                  : 'No description provided.';

              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.domain),
                ),
                title: Text(department.name),
                subtitle: Text(
                  descriptionDisplay,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DepartmentDetailScreen(department: department),
                    ),
                  );
                  _loadDepartments(); // Reload list after returning from details/edit
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddDepartmentScreen()),
          );
          _loadDepartments(); // Refresh list after adding a new department
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}