// lib/payment/payment_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'bluetooth_printer_controller.dart';
import 'bluetooth_printer_preview.dart';

class BluetoothPrinterView extends StatelessWidget {
  const BluetoothPrinterView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BluetoothPrinterController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Printer Thermal")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(controller.message),

            const SizedBox(height: 8),

            /// PREVIEW STRUK (UI)
            BluetoothPrinterPreview(payment: controller.payment),

            const SizedBox(height: 12),

            /// BUTTON CETAK
            ElevatedButton.icon(
              onPressed: controller.connected ? controller.printReceipt : null,
              icon: const Icon(Icons.print),
              label: const Text("Cetak Struk"),
            ),

            const SizedBox(height: 12),

            /// PILIH UKURAN KERTAS
            Row(
              children: [
                const Text("Ukuran kertas"),
                const SizedBox(width: 12),
                DropdownButton(
                  value: controller.paperSize,
                  items: controller.paperOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    controller.paperSize = v!;
                    controller.notifyListeners();
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// BUTTON BLUETOOTH
            Row(
              children: [
                ElevatedButton(
                  onPressed: controller.searchDevices,
                  child: controller.loading
                      ? const CircularProgressIndicator()
                      : const Text("Cari Printer"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: controller.connected
                      ? controller.disconnect
                      : null,
                  child: const Text("Disconnect"),
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// LIST PRINTER
            Expanded(
              child: ListView.builder(
                itemCount: controller.devices.length,
                itemBuilder: (_, i) {
                  final device = controller.devices[i];
                  return ListTile(
                    title: Text(device.name),
                    subtitle: Text(device.macAdress),
                    trailing: controller.connectedMac == device.macAdress
                        ? const Icon(Icons.bluetooth_connected)
                        : null,
                    onTap: () => controller.connect(device.macAdress),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
