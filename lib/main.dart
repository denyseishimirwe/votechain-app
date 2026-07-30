import 'package:flutter/material.dart';
import 'presentation/auditor/view/auditor_home_page.dart';

void main() {
  runApp(const VoteChainApp());
}

class VoteChainApp extends StatelessWidget {
  const VoteChainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VoteChain',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
      ),
      home: const AuditorHomePage(),
    );
  }
  
}