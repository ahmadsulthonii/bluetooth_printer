// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'bluetooth_printer/bluetooth_printer_controller.dart';
import 'bluetooth_printer/bluetooth_printer_view.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BluetoothPrinterController()..init(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BluetoothPrinterView(),
    );
  }
}
