import 'package:flutter/material.dart';

class ExportReportPage extends StatelessWidget {
  const ExportReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Report'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('PDF Report Generated'),
              ),
            );
          },
          child: const Text('Generate PDF'),
        ),
      ),
    );
  }
}