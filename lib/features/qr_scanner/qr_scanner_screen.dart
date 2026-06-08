import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zign/common/widgets/custom_toast.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/languages/app_localizations.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  final _logger = Logger();
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final String? raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;

    _logger.d('QR scanned: $raw');

    _isProcessing = true;
    _controller.stop();

    final uri = Uri.tryParse(raw);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host == 'esign-web-xi.vercel.app' &&
        uri.path == '/mobile-verify' &&
        uri.queryParameters.containsKey('user_id') &&
        uri.queryParameters['user_id']!.isNotEmpty) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
      if (mounted) context.pop();
    } else {
      if (mounted) {
        final loc = AppLocalizations.of(context);
        showTopNotification(
          context,
          loc?.qrCodeInvalid ?? 'QR code invalid',
          NotificationType.failure,
        );
        Timer(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _isProcessing = false);
            _controller.start();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Scan QR Code',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, child) {
              return IconButton(
                icon: Icon(
                  value.torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color: Colors.white,
                ),
                onPressed: _controller.toggleTorch,
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          _ScannerOverlay(),
        ],
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const double scanAreaSize = 260.0;
    const double cornerLength = 30.0;
    const double cornerRadius = 6.0;
    const double strokeWidth = 4.0;
    const Color cornerColor = AppColors.primaryColor;

    return Stack(
      children: [
        // Semi-transparent mask
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.55),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Center(
                child: Container(
                  width: scanAreaSize,
                  height: scanAreaSize,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(cornerRadius),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Corner decorations
        Center(
          child: SizedBox(
            width: scanAreaSize,
            height: scanAreaSize,
            child: CustomPaint(
              painter: _CornerPainter(
                cornerLength: cornerLength,
                cornerRadius: cornerRadius,
                strokeWidth: strokeWidth,
                color: cornerColor,
              ),
            ),
          ),
        ),
        // Hint text
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.18,
          left: 0,
          right: 0,
          child: const Text(
            'Point your camera at a QR code',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerPainter extends CustomPainter {
  final double cornerLength;
  final double cornerRadius;
  final double strokeWidth;
  final Color color;

  const _CornerPainter({
    required this.cornerLength,
    required this.cornerRadius,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double w = size.width;
    final double h = size.height;
    final double cl = cornerLength;
    final double r = cornerRadius;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, cl)
        ..arcToPoint(Offset(r, r), radius: Radius.circular(r), clockwise: false)
        ..lineTo(cl, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - cl, 0)
        ..arcToPoint(Offset(w - r, r), radius: Radius.circular(r))
        ..lineTo(w, cl),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, h - cl)
        ..arcToPoint(Offset(r, h - r), radius: Radius.circular(r))
        ..lineTo(cl, h),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - cl, h)
        ..arcToPoint(Offset(w - r, h - r), radius: Radius.circular(r), clockwise: false)
        ..lineTo(w, h - cl),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.cornerLength != cornerLength;
}
