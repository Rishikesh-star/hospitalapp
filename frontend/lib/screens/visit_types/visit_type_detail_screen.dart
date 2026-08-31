import 'package:flutter/material.dart';
import '../../models/visit_type.dart';

class VisitTypeDetailScreen extends StatelessWidget {
  final VisitType visitType;

  const VisitTypeDetailScreen({super.key, required this.visitType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(visitType.name),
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
                        visitType.name.isNotEmpty
                            ? visitType.name[0].toUpperCase()
                            : 'V',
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
                            visitType.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Visit Type ID: ${visitType.id ?? "N/A"}',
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

            // Visit Type Details
            const Text(
              'Visit Type Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Visit Type Name'),
                    subtitle: Text(visitType.name),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.tag_outlined),
                    title: const Text('System ID'),
                    subtitle: Text(visitType.id?.toString() ?? 'N/A'),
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