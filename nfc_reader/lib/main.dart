import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: NFCReaderScreen(),
    );
  }
}

class NFCReaderScreen extends StatefulWidget {
  const NFCReaderScreen({super.key});

  @override
  State<NFCReaderScreen> createState() => _NFCReaderScreenState();
}

class _NFCReaderScreenState extends State<NFCReaderScreen> {
  final List<String> _nfcIds = [];
  bool _isScanning = false;
  double _progressValue = 0.0;
  Color _statusColor = Colors.blue;
  String _statusText = "Tekan tombol untuk memulai pemindaian";

 @override
  void initState() {
    super.initState();
    _checkNFCAvailability();
  }

  void _checkNFCAvailability() async {
    NfcAvailability availability = await NfcManager.instance.checkAvailability();
    if(availability != NfcAvailability.enabled) {
      setState(() {
        _statusColor = Colors.red;
        _nfcIds.add("NFC tidak tersedia pada perangkat ini!");
      });
    }
  }

  void _startNFCScan() {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
      _progressValue = 0.2;
      _statusColor = Colors.orange;
      _statusText = "Scanning NFC....";
    });


    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        String timestamp = DateFormat (
          'yyyy-MM-dd HH:mm:ss'
        ).format(DateTime.now());

        String? nfcId;

        nfcId = tag.toString();

        if (nfcId != null && nfcId.isNotEmpty) {
          setState(() {
            _nfcIds.insert(0,"$timestamp - NFC ID: $nfcId");
            _progressValue = 1.0;
            _statusColor = Colors.green;
            _statusText = "Kartu Berhasil dibaca";
          });
        } else {
          setState(() {
            _nfcIds.insert(0,"$timestamp - Tidak dapat membaca ID NFC");
            _progressValue = 1.0;
            _statusColor = Colors.red;
            _statusText = "Gagal membaca kartu";
          });
        }
      }
    );
  }

  void _stopNFCScan() async {
    await NfcManager.instance.stopSession();
    setState(() {
      _isScanning = false;
      _progressValue = 0.0;
      _statusColor = Colors.blue;
      _statusText = "Tekan tombol untuk memulai pemindaian";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("NFC Reader")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _statusColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _statusText,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              )
              SizedBox(height: 20),
              AnimatedContainer(
                duration: Duration(milliseconds: 500),
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: LinearProgressIndicator(
                  value: _progressValue,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              )
            ],
          ),
        ),
      )
      )
    )
  }
}