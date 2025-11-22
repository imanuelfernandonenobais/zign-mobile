import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SignatureOverlay extends StatefulWidget {
  final Uint8List image;
  final Offset position;
  final double width;
  final double height;
  final double originalWidth;

  final Function(Offset newPos) onMove;
  final Function(double newW, double newH, Offset newPos) onResize;

  const SignatureOverlay({
    super.key,
    required this.image,
    required this.position,
    required this.width,
    required this.height,
    required this.originalWidth,
    required this.onMove,
    required this.onResize,
  });

  @override
  State<SignatureOverlay> createState() => _SignatureOverlayState();
}

class _SignatureOverlayState extends State<SignatureOverlay> {
  late Offset pos;
  late double w;
  late double h;
  double aspectRatio = 1.0;

  double _startW = 0;
  double _startH = 0;
  Offset _startPos = Offset.zero;
  Offset _startFocalPoint = Offset.zero;

  // --- KONFIGURASI UX ---
  static const double handleSize = 16.0;      // Ukuran visual bulatan pink
  static const double touchTargetSize = 48.0; // Area sentuh transparan (diperbesar agar mudah ditarik)
  static const double minWidth = 50.0;
  static const double maxWidth = 400.0;

  @override
  void initState() {
    super.initState();
    _syncState();
  }

  @override
  void didUpdateWidget(covariant SignatureOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.position != widget.position ||
        oldWidget.width != widget.width ||
        oldWidget.height != widget.height) {
      _syncState();
    }
  }

  void _syncState() {
    pos = widget.position;
    w = widget.width;
    h = widget.height;
    if (h != 0) {
      aspectRatio = w / h;
    } else {
      aspectRatio = 1.0;
    }
  }

  double _clampWidth(double targetW) {
    return targetW.clamp(minWidth, maxWidth);
  }

  void _updateGeometry(double newW, double newH, Offset newPos) {
    setState(() {
      w = newW;
      h = newH;
      pos = newPos;
    });
    widget.onResize(w, h, pos);
  }

  @override
  Widget build(BuildContext context) {
    // Offset ini memastikan titik TENGAH area sentuh ada tepat di sudut border gambar.
    const double offset = -touchTargetSize / 2;

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      // Kita tidak set width/height di Positioned ini agar Stack bisa meluap (overflow)
      // untuk menampung handle yang keluar dari kotak.
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none, // PENTING: Agar handle terlihat & bisa disentuh di luar kotak
          children: [
            // 1. GAMBAR UTAMA (Geser & Zoom)
            Positioned.fill(
              child: GestureDetector(
                onScaleStart: (details) {
                  _startW = w;
                  _startH = h;
                  _startPos = pos;
                  _startFocalPoint = details.focalPoint;
                },
                onScaleUpdate: (details) {
                  // Scale Logic
                  double targetW = _startW * details.scale;
                  double newW = _clampWidth(targetW);
                  double newH = newW / aspectRatio;

                  // Position Logic (Center Zoom)
                  Offset dragDelta = details.focalPoint - _startFocalPoint;
                  double diffW = newW - _startW;
                  double diffH = newH - _startH;
                  Offset zoomOffset = Offset(diffW / 2, diffH / 2);
                  Offset newPos = _startPos + dragDelta - zoomOffset;

                  _updateGeometry(newW, newH, newPos);
                },
                child: CustomPaint(
                  painter: _DashedRectPainter(
                    color: const Color(0xFFE36A87),
                    strokeWidth: 2,
                    dash: 6,
                    gap: 4,
                  ),
                  child: Container(
                    color: const Color(0xFFFFE4EC).withOpacity(0.3),
                    child: Image.memory(
                      widget.image,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),

            // // 2. HANDLE: TOP-LEFT
            // Positioned(
            //   top: offset,
            //   left: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeUpLeft,
            //     onDrag: (delta) {
            //       double changeW = -delta.dx;
            //       double targetW = w + changeW;
            //       double newW = _clampWidth(targetW);
            //       double newH = newW / aspectRatio;
            //
            //       double shiftX = newW - w;
            //       double shiftY = newH - h;
            //       _updateGeometry(newW, newH, pos - Offset(shiftX, shiftY));
            //     },
            //   ),
            // ),
            //
            // // 3. HANDLE: TOP-RIGHT
            // Positioned(
            //   top: offset,
            //   right: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeUpRight,
            //     onDrag: (delta) {
            //       double changeW = delta.dx;
            //       double targetW = w + changeW;
            //       double newW = _clampWidth(targetW);
            //       double newH = newW / aspectRatio;
            //
            //       double shiftY = newH - h;
            //       _updateGeometry(newW, newH, pos - Offset(0, shiftY));
            //     },
            //   ),
            // ),
            //
            // // 4. HANDLE: BOTTOM-LEFT
            // Positioned(
            //   bottom: offset,
            //   left: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeDownLeft,
            //     onDrag: (delta) {
            //       double changeW = -delta.dx;
            //       double targetW = w + changeW;
            //       double newW = _clampWidth(targetW);
            //       double newH = newW / aspectRatio;
            //
            //       double shiftX = newW - w;
            //       _updateGeometry(newW, newH, pos - Offset(shiftX, 0));
            //     },
            //   ),
            // ),
            //
            // // 5. HANDLE: BOTTOM-RIGHT
            // Positioned(
            //   bottom: offset,
            //   right: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeDownRight,
            //     onDrag: (delta) {
            //       double changeW = delta.dx;
            //       double targetW = w + changeW;
            //       double newW = _clampWidth(targetW);
            //       double newH = newW / aspectRatio;
            //
            //       _updateGeometry(newW, newH, pos);
            //     },
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildCornerHandle({
    required SystemMouseCursor cursor,
    required Function(Offset delta) onDrag,
  }) {
    return GestureDetector(
      // HitTestBehavior.opaque PENTING agar area transparan tetap bisa disentuh!
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        onDrag(details.delta);
      },
      child: MouseRegion(
        cursor: cursor,
        child: Container(
          width: touchTargetSize, // 48.0 (Luas)
          height: touchTargetSize,// 48.0 (Luas)
          alignment: Alignment.center,
          // Debug color (hapus komentarnya jika ingin melihat area sentuh):
          // color: Colors.green.withOpacity(0.3),
          color: Colors.transparent,
          child: Container(
            width: handleSize, // 16.0 (Visual kecil)
            height: handleSize,// 16.0 (Visual kecil)
            decoration: BoxDecoration(
              color: const Color(0xFFE36A87),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Painter tetap sama
class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  _DashedRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()..addRect(Offset.zero & size);

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}