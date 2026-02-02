import 'dart:async';
import 'package:get/get.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class ScannerController extends GetxController {
  QRViewController? qrController;
  StreamSubscription<Barcode>? _scanSub;
  bool _handled = false;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    _scanSub?.cancel();
    _scanSub = null;
    // qr_code_scanner_plus 已不需要手动 dispose（卸载 QRView 时会自销毁）
    qrController = null;
    super.onClose();
  }

  void onQRViewCreated(QRViewController controller) {
    qrController = controller;
    _handled = false;

    _scanSub?.cancel();
    _scanSub = controller.scannedDataStream.listen((barcode) {
      if (_handled) return;
      final code = (barcode.code ?? '').trim();
      if (code.isEmpty) return;
      _handled = true;
      controller.pauseCamera();
      Get.back(result: code);
    });
  }

  Future<void> pauseCamera() async {
    try {
      await qrController?.pauseCamera();
    } catch (_) {}
  }

  Future<void> resumeCamera() async {
    try {
      await qrController?.resumeCamera();
    } catch (_) {}
  }
}