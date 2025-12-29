import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal_windows.dart';
import 'payment.dart';

class BluetoothPrinterController extends ChangeNotifier {
  /// ===== STATE =====
  bool connected = false;
  bool loading = false;

  String message = '';
  String? connectedMac;

  String paperSize = "58 mm";
  final List<String> paperOptions = ["58 mm", "80 mm"];

  List<BluetoothInfo> devices = [];

  late Payment payment;

  /// ===== INIT =====
  Future<void> init() async {
    payment = _dummyPayment();
    await _checkBluetooth();
  }

  Future<void> _checkBluetooth() async {
    bool enabled = await PrintBluetoothThermal.bluetoothEnabled;
    message = enabled
        ? "Bluetooth aktif, silakan cari printer"
        : "Bluetooth tidak aktif";
    notifyListeners();
  }

  /// ===== BLUETOOTH =====
  Future<void> searchDevices() async {
    loading = true;
    message = "Mencari printer...";
    notifyListeners();

    devices = await PrintBluetoothThermal.pairedBluetooths;

    loading = false;
    message = devices.isEmpty
        ? "Printer belum dipairing"
        : "Pilih printer untuk terhubung";
    notifyListeners();
  }

  Future<void> connect(String mac) async {
    loading = true;
    notifyListeners();

    final result = await PrintBluetoothThermal.connect(macPrinterAddress: mac);

    connected = result;
    connectedMac = result ? mac : null;
    message = result ? "Printer terhubung" : "Gagal terhubung";

    loading = false;
    notifyListeners();
  }

  Future<void> disconnect() async {
    await PrintBluetoothThermal.disconnect;
    connected = false;
    connectedMac = null;
    message = "Printer terputus";
    notifyListeners();
  }

  Future<List<int>> printLogo(Generator generator) async {
    List<int> bytes = [];

    final ByteData data = await rootBundle.load('assets/logo.png');
    final Uint8List buffer = Uint8List.fromList(data.buffer.asUint8List());

    final img.Image? image = img.decodeImage(buffer);
    if (image == null) return bytes;

    final resized = img.copyResize(
      image,
      width: 180, // sesuaikan
    );

    bytes += generator.image(resized, align: PosAlign.center);

    return bytes;
  }

  /// ===== PRINT =====
  Future<void> printReceipt() async {
    if (!connected) {
      message = "Printer belum terhubung";
      notifyListeners();
      return;
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperSize == "58 mm" ? PaperSize.mm58 : PaperSize.mm80,
      profile,
    );

    List<int> bytes = [];
    bytes += generator.reset();

    bytes += await printLogo(generator);

    bytes += generator.text(
      payment.schoolName,
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text(
      "STRUK PEMBAYARAN",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.hr();

    bytes += generator.text("Nama : ${payment.studentName}");
    bytes += generator.text("NIS  : ${payment.nis}");
    bytes += generator.text("Kelas: ${payment.className}");
    bytes += generator.text("Tanggal: ${payment.paymentDate}");
    bytes += generator.hr();

    for (var d in payment.details) {
      bytes += generator.row([
        PosColumn(text: d.description, width: 8),
        PosColumn(
          text: "Rp ${d.amount.toStringAsFixed(0)}",
          width: 4,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.hr();
    bytes += generator.row([
      PosColumn(
        text: "TOTAL",
        width: 8,
        styles: const PosStyles(bold: true, align: PosAlign.right),
      ),
      PosColumn(
        text: "Rp ${payment.total.toStringAsFixed(0)}",
        width: 4,
        styles: const PosStyles(bold: true, align: PosAlign.right),
      ),
    ]);

    bytes += generator.feed(3);

    final printed = Platform.isWindows
        ? await PrintBluetoothThermalWindows.writeBytes(bytes: bytes)
        : await PrintBluetoothThermal.writeBytes(bytes);

    message = printed ? "Struk tercetak" : "Gagal mencetak";
    notifyListeners();
  }

  /// ===== DUMMY DATA =====
  Payment _dummyPayment() {
    final now = DateTime.now();
    return Payment(
      schoolName: "Sekolah Teladan",
      studentName: "Sakira Talita",
      nis: "123456",
      className: "7A",
      paymentDate:
          "${now.day.toString().padLeft(2, '0')} ${_monthName(now.month)} ${now.year}",
      details: [
        PaymentDetail(description: "SPP November", amount: 250000),
        PaymentDetail(description: "Seragam", amount: 150000),
      ],
      total: 400000,
    );
  }

  static String _monthName(int m) {
    const months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    return months[m - 1];
  }
}
