import 'package:flutter/material.dart';
import '../../models/visit_type.dart';
import '../../services/api_service.dart';
import 'add_visit_type_screen.dart';
import 'visit_type_detail_screen.dart';

class VisitTypeListScreen extends StatefulWidget {
  const VisitTypeListScreen({super.key});

  @override
  State<VisitTypeListScreen> createState() => _VisitTypeListScreenState();
}

class _VisitTypeListScreenState extends State<VisitTypeListScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<VisitType>> _visitTypesFuture;

  @override
  void initState() {
    super.initState();
    _loadVisitTypes();
  }

  void _loadVisitTypes() {
    setState(() {
      _visitTypesFuture = _apiService.getVisitTypes().then((data) {
        return data.map((json) => VisitType.fromJson(json)).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Types'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitTypes,
          )
        ],
      ),
      body: FutureBuilder<List<VisitType>>(
        future: _visitTypesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error loading visit types: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No visit types found. Add one!'));
          }

          final visitTypes = snapshot.data!;
          return ListView.builder(
            itemCount: visitTypes.length,
            itemBuilder: (context, index) {
              final visitType = visitTypes[index];

              final idDisplay = visitType.id != null ? 'ID: ${visitType.id}' : 'ID: N/A';

              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.category),
                ),
                title: Text(visitType.name),
                subtitle: Text(idDisplay),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VisitTypeDetailScreen(visitType: visitType),
                    ),
                  );
                  _loadVisitTypes(); // Reload list after returning from details/edit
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
            MaterialPageRoute(builder: (context) => const AddVisitTypeScreen()),
          );
          _loadVisitTypes(); // Refresh list after adding
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}