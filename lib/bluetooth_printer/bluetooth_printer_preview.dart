import 'package:bluetooth_printer/bluetooth_printer/payment.dart';
import 'package:flutter/material.dart';

/// ----------------- PREVIEW WIDGET -----------------
class BluetoothPrinterPreview extends StatelessWidget {
  final Payment payment;

  const BluetoothPrinterPreview({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    // Simple mobile preview that resembles a receipt
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // logo area
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [Icon(Icons.school, size: 36)],
            ),
            const SizedBox(height: 8),
            Text(
              payment.schoolName,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Divider(thickness: 1),
            const SizedBox(height: 6),

            // Student info
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nama : ${payment.studentName}"),
                  Text("NIS  : ${payment.nis}"),
                  Text("Kelas: ${payment.className}"),
                  Text("Tanggal: ${payment.paymentDate}"),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(thickness: 1),
            const SizedBox(height: 6),

            // Details
            Column(
              children: payment.details.map((d) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(d.description)),
                      Text("Rp ${d.amount.toStringAsFixed(0)}"),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 8),
            const Divider(thickness: 1),
            const SizedBox(height: 6),

            // Total
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "TOTAL",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  "Rp ${payment.total.toStringAsFixed(0)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              "*** Terima kasih telah membayar ***",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
