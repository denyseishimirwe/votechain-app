import 'package:flutter/material.dart';

class VerifyReceiptPage extends StatefulWidget {
  const VerifyReceiptPage({super.key});

  @override
  State<VerifyReceiptPage> createState() => _VerifyReceiptPageState();
}

class _VerifyReceiptPageState extends State<VerifyReceiptPage> {
  final TextEditingController controller = TextEditingController();

  String result = '';
  bool isSuccess = false;

  void verifyReceipt() {
    final receiptCode = controller.text.trim();

    setState(() {
      if (receiptCode.isNotEmpty) {
        result = '✓ Vote Counted Successfully';
        isSuccess = true;
      } else {
        result = '✗ Receipt Not Found';
        isSuccess = false;
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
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
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: verifyReceipt,
                child: const Text('Verify'),
              ),
            ),
            const SizedBox(height: 20),
            if (result.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    result,
                    style: TextStyle(
                      color: isSuccess ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}