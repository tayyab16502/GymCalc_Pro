import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_theme.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> with WidgetsBindingObserver {
  final MobileScannerController cameraController = MobileScannerController(
    formats: const [BarcodeFormat.all],
  );
  bool _isScanned = false;
  PermissionStatus _permissionStatus = PermissionStatus.denied;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialPermissionCheck();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    cameraController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _permissionStatus.isPermanentlyDenied) {
      _initialPermissionCheck();
    }
  }

  Future<void> _initialPermissionCheck() async {
    final status = await Permission.camera.status;

    if (status.isDenied) {
      final result = await Permission.camera.request();
      setState(() {
        _permissionStatus = result;
        _isChecking = false;
      });
    } else {
      setState(() {
        _permissionStatus = status;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.text),
          onPressed: () => context.pop(),
        ),
        title: Text('Scan Barcode or QR', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isChecking
          ? Center(child: CircularProgressIndicator(color: context.primary))
          : _permissionStatus.isGranted
          ? _buildScanner()
          : _buildPermissionError(),
    );
  }

  Widget _buildScanner() {
    return Stack(
      alignment: Alignment.center,
      children: [
        MobileScanner(
          controller: cameraController,
          onDetect: (capture) {
            if (!_isScanned) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _isScanned = true;
                  context.pop(barcode.rawValue);
                  break;
                }
              }
            }
          },
        ),
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            border: Border.all(color: context.primary, width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0, left: 0, right: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(color: context.primary.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)
                      ]
                  ),
                ),
              )
            ],
          ),
        ),
        Positioned(
          bottom: 100,
          child: Text('Scanning for Barcode / QR Code...', style: TextStyle(color: context.textSecondary, fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildPermissionError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera, size: 80, color: Colors.redAccent),
            const SizedBox(height: 24),
            Text(
              'Camera Access Needed',
              style: TextStyle(color: context.text, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'To scan food items, please allow camera access in your phone settings.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  if (_permissionStatus.isPermanentlyDenied) {
                    openAppSettings();
                  } else {
                    final result = await Permission.camera.request();
                    setState(() { _permissionStatus = result; });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  _permissionStatus.isPermanentlyDenied ? 'OPEN SETTINGS' : 'ALLOW CAMERA',
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}