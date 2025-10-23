// lib/main.dart
import 'dart:async';
import 'dart:io';
import 'package:bluetooth_printer/payment_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:print_bluetooth_thermal/post_code.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal_windows.dart';
import 'package:bluetooth_printer/payment.dart';

void main() {
  runApp(const MyApp());
}

/// ----------------- APP -----------------
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  int _batteryLevel = 0;
  String? _connectedMac;
  String _info = "";
  String _msj = '';
  bool connected = false;
  List<BluetoothInfo> items = [];
  final List<String> _options = [
    "permission bluetooth granted",
    "bluetooth enabled",
    "connection status",
    "update info",
  ];

  String _selectSize = "2";
  final _txtText = TextEditingController(text: "Hello developer");
  bool _progress = false;
  String _msjprogress = "";

  String optionprinttype = "58 mm";
  List<String> options = ["58 mm", "80 mm"];

  // Dummy payment data (you can replace/update this dynamically)
  late Payment paymentData;

  @override
  void initState() {
    super.initState();
    initPlatformState();

    paymentData = Payment(
      schoolName: "SMA Negeri 1 Jakarta",
      studentName: "Ahmad Rafi",
      nis: "123456",
      className: "XII IPA 2",
      paymentDate: _formatToday(),
      details: [
        PaymentDetail(description: "SPP Bulan Oktober", amount: 250000),
        PaymentDetail(description: "Uang Kegiatan", amount: 100000),
        PaymentDetail(description: "Seragam Olahraga", amount: 150000),
      ],
      total: 500000,
    );
  }

  static String _formatToday() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')} ${_monthName(now.month)} ${now.year}";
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Printer Thermal - Payment Demo',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Printer Thermal - Payment Demo'),
          actions: [
            PopupMenuButton(
              elevation: 3.2,
              onCanceled: () {
                // ignore
              },
              tooltip: 'Menu',
              onSelected: (Object select) async {
                String sel = select as String;
                if (sel == "permission bluetooth granted") {
                  bool status =
                      await PrintBluetoothThermal.isPermissionBluetoothGranted;
                  setState(() {
                    _info = "permission bluetooth granted: $status";
                  });
                } else if (sel == "bluetooth enabled") {
                  bool state = await PrintBluetoothThermal.bluetoothEnabled;
                  setState(() {
                    _info = "Bluetooth enabled: $state";
                  });
                } else if (sel == "update info") {
                  initPlatformState();
                } else if (sel == "connection status") {
                  final bool result =
                      await PrintBluetoothThermal.connectionStatus;
                  connected = result;
                  setState(() {
                    _info = "connection status: $result";
                  });
                }
              },
              itemBuilder: (BuildContext context) {
                return _options.map((String option) {
                  return PopupMenuItem(value: option, child: Text(option));
                }).toList();
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info
                Text('Info: $_info'),
                const SizedBox(height: 6),
                Text(_msj),
                const SizedBox(height: 8),

                // Preview of payment receipt
                PaymentPreview(payment: paymentData),

                // Print button for payment
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: connected
                            ? () => printPaymentReceipt(paymentData)
                            : null,
                        icon: const Icon(Icons.print),
                        label: const Text("Cetak Struk Pembayaran"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Option to edit sample data quickly (opens simple dialog)
                    // ElevatedButton(
                    //   onPressed: () => _editSampleData(context),
                    //   child: const Text("Edit"),
                    // ),
                  ],
                ),

                const SizedBox(height: 12),

                // Bluetooth control area (search/connect/test)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Type print"),
                    DropdownButton<String>(
                      value: optionprinttype,
                      items: options.map((String option) {
                        return DropdownMenuItem<String>(
                          value: option,
                          child: Text(option),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          optionprinttype = newValue!;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          getBluetoots();
                        },
                        child: Row(
                          children: [
                            if (_progress)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 2,
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(_progress ? _msjprogress : "Search"),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: connected ? disconnect : null,
                        child: const Text("Disconnect"),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: connected ? checkPrinterBattery : null,
                        child: const Text("Cek Baterai Printer"),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey.withAlpha(40),
                  ),
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        onTap: () {
                          String mac = items[index].macAdress;
                          connect(mac);
                        },
                        title: Text('Name: ${items[index].name}'),
                        subtitle: Text("macAddress: ${items[index].macAdress}"),
                        trailing:
                            (_connectedMac != null &&
                                _connectedMac == items[index].macAdress)
                            ? const Icon(
                                Icons.bluetooth_connected,
                                color: Colors.blue,
                              )
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------------- PLATFORM / BLUETOOTH -----------------
  Future<void> initPlatformState() async {
    String platformVersion;
    int porcentbatery = 0;
    try {
      platformVersion = await PrintBluetoothThermal.platformVersion;
      porcentbatery = await PrintBluetoothThermal.batteryLevel;
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    if (!mounted) return;

    final bool result = await PrintBluetoothThermal.bluetoothEnabled;
    if (result) {
      _msj = "Bluetooth enabled, please search and connect";
    } else {
      _msj = "Bluetooth not enabled";
    }

    // ---- updated: set both info text and battery level in state ----
    setState(() {
      _batteryLevel = porcentbatery;
      _info = "$platformVersion ($porcentbatery% battery)";
    });
  }

  Future<void> getBluetoots() async {
    setState(() {
      _progress = true;
      _msjprogress = "Searching...";
      items = [];
    });
    final List<BluetoothInfo> listResult =
        await PrintBluetoothThermal.pairedBluetooths;

    setState(() {
      _progress = false;
    });

    if (listResult.isEmpty) {
      _msj =
          "No paired bluetooth devices found. Pair your printer from OS settings.";
    } else {
      _msj = "Touch an item in the list to connect";
    }

    setState(() {
      items = listResult;
    });
  }

  Future<void> checkPrinterBattery() async {
    try {
      final int level = await PrintBluetoothThermal.batteryLevel;
      setState(() {
        _batteryLevel = level;
        _msj = "Battery level: $_batteryLevel%";
      });
      print("Printer battery level: $_batteryLevel%");
    } catch (e) {
      setState(() {
        _msj = "Gagal membaca baterai printer";
      });
      print("Error checking battery: $e");
    }
  }

  Future<void> connect(String mac) async {
    setState(() {
      _progress = true;
      _msjprogress = "Connecting...";
      connected = false;
    });

    final bool result = await PrintBluetoothThermal.connect(
      macPrinterAddress: mac,
    );
    print("state connected $result");

    if (result) {
      connected = true;
      _connectedMac = mac;
      await checkPrinterBattery(); // <--- cek baterai setelah konek
    } else {
      _connectedMac = null;
    }

    setState(() {
      _progress = false;
      _msj = result ? "Connected to $mac" : "Failed to connect to $mac";
    });
  }

  Future<void> disconnect() async {
    final bool status = await PrintBluetoothThermal.disconnect;
    setState(() {
      connected = false;
      _connectedMac = null; // <-- clear connected mac
      _msj = status ? "Disconnected" : "Disconnect command sent";
    });
    print("status disconnect $status");
  }

  Future<void> printTest() async {
    bool conexionStatus = await PrintBluetoothThermal.connectionStatus;
    if (conexionStatus) {
      bool result = false;
      if (Platform.isWindows) {
        List<int> ticket = await testWindows();
        result = await PrintBluetoothThermalWindows.writeBytes(bytes: ticket);
      } else {
        List<int> ticket = await testTicket();
        result = await PrintBluetoothThermal.writeBytes(ticket);
      }
      setState(() {
        _msj = "Print test result: $result";
      });
    } else {
      setState(() {
        _msj = "No device connected for test";
      });
      disconnect();
    }
  }

  Future<void> printWithoutPackage() async {
    bool connectionStatus = await PrintBluetoothThermal.connectionStatus;
    if (connectionStatus) {
      String text = "${_txtText.text}\n";
      bool result = await PrintBluetoothThermal.writeString(
        printText: PrintTextSize(size: int.parse(_selectSize), text: text),
      );
      setState(() {
        _msj = "printed status: $result";
      });
    } else {
      setState(() {
        _msj = "no connected device";
      });
    }
  }

  Future<List<int>> testTicket() async {
    List<int> bytes = [];
    final profile = await CapabilityProfile.load();
    final generator = Generator(
      optionprinttype == "58 mm" ? PaperSize.mm58 : PaperSize.mm80,
      profile,
    );
    bytes += generator.reset();
    bytes += generator.text(
      'Test Print',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text('Printer test line 1');
    bytes += generator.feed(2);
    return bytes;
  }

  Future<List<int>> testWindows() async {
    List<int> bytes = [];
    bytes += PostCode.text(text: "Size normal", fontSize: FontSize.normal);
    bytes += PostCode.enter();
    bytes += PostCode.enter(nEnter: 3);
    return bytes;
  }

  // ----------------- PRINT PAYMENT -----------------
  Future<void> printPaymentReceipt(Payment payment) async {
    bool status = await PrintBluetoothThermal.connectionStatus;
    if (!status) {
      setState(() {
        _msj = "Printer belum terhubung";
      });
      return;
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      optionprinttype == "58 mm" ? PaperSize.mm58 : PaperSize.mm80,
      profile,
    );

    List<int> bytes = [];
    bytes += generator.reset();

    // Header
    bytes += generator.text(
      payment.schoolName,
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text(
      "STRUK PEMBAYARAN",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text('------------------------------');

    // Student info
    bytes += generator.text("Nama : ${payment.studentName}");
    bytes += generator.text("NIS  : ${payment.nis}");
    bytes += generator.text("Kelas: ${payment.className}");
    bytes += generator.text("Tanggal: ${payment.paymentDate}");
    bytes += generator.text('------------------------------');

    // Details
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

    bytes += generator.text('------------------------------');

    // Total (use row with emphasis)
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

    bytes += generator.text('------------------------------');
    bytes += generator.text(
      "***Terima kasih telah membayar",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      "Semoga sukses selalu!",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(3);

    // Send to printer
    bool printed = false;
    if (Platform.isWindows) {
      printed = await PrintBluetoothThermalWindows.writeBytes(bytes: bytes);
    } else {
      printed = await PrintBluetoothThermal.writeBytes(bytes);
    }

    setState(() {
      _msj = printed ? "Struk berhasil dicetak" : "Gagal cetak struk";
    });
  }

  // ----------------- Helper: edit sample data -----------------
  void _editSampleData(BuildContext context) {
    final studentCtrl = TextEditingController(text: paymentData.studentName);
    final nisCtrl = TextEditingController(text: paymentData.nis);
    final kelasCtrl = TextEditingController(text: paymentData.className);
    final totalCtrl = TextEditingController(
      text: paymentData.total.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Sample Data"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: studentCtrl,
                decoration: const InputDecoration(labelText: "Nama"),
              ),
              TextField(
                controller: nisCtrl,
                decoration: const InputDecoration(labelText: "NIS"),
              ),
              TextField(
                controller: kelasCtrl,
                decoration: const InputDecoration(labelText: "Kelas"),
              ),
              TextField(
                controller: totalCtrl,
                decoration: const InputDecoration(labelText: "Total (angka)"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                paymentData = Payment(
                  schoolName: paymentData.schoolName,
                  studentName: studentCtrl.text,
                  nis: nisCtrl.text,
                  className: kelasCtrl.text,
                  paymentDate: _formatToday(),
                  details: paymentData.details, // keep details same for now
                  total:
                      double.tryParse(totalCtrl.text.replaceAll(",", "")) ??
                      paymentData.total,
                );
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
