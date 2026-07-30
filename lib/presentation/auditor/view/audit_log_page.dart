import 'package:flutter/material.dart';

class AuditLogPage extends StatelessWidget {
  const AuditLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final logs = [
      'Election Created',
      'Candidate Added',
      'Election Published',
      'Vote Submitted',
      'Election Closed',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Log'),
      ),
      body: ListView.builder(
        itemCount: logs.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.history),
            title: Text(logs[index]),
            subtitle: Text(
              DateTime.now().toString(),
            ),
          );
        },
      ),
    );
  }
}