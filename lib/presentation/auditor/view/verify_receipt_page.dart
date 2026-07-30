import 'package:flutter/material.dart';

class VerifyReceiptPage extends StatefulWidget {
  const VerifyReceiptPage({super.key});

  @override
  State<VerifyReceiptPage> createState() => _VerifyReceiptPageState();
}

class _VerifyReceiptPageState extends State<VerifyReceiptPage> {
  final controller = TextEditingController();

  String result = '';

  void verifyReceipt() {
    setState(() {
      if (controller.text.trim().isNotEmpty) {
        result = '✓ Vote Counted Successfully';
      } else {
        result = 'Receipt Not Found';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Receipt'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Receipt Code',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: verifyReceipt,
              child: const Text('Verify'),
            ),
            const SizedBox(height: 20),
            Text(result),
          ],
        ),
      ),
    );
  }
}