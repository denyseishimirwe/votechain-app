import 'package:flutter/material.dart';
import 'audit_log_page.dart';
import 'verify_receipt_page.dart';
import 'export_report_page.dart';

class AuditorHomePage extends StatelessWidget {
  const AuditorHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auditor Dashboard'),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Audit Log'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuditLogPage(),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Verify Receipt'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const VerifyReceiptPage(),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Export Report'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ExportReportPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}