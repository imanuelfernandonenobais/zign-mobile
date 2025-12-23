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

  // TAMBAHKAN 2 VARIABLE INI
  final double boundaryWidth;
  final double boundaryHeight;

  final Function(Offset newPos) onMove;
  final Function(double newW, double newH, Offset newPos) onResize;

  const SignatureOverlay({
    super.key,
    required this.image,
    required this.position,
    required this.width,
    required this.height,
    required this.originalWidth,
    // WAJIB DIISI DARI PARENT
    required this.boundaryWidth,
    required this.boundaryHeight,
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
  static const double touchTargetSize = 48.0; // Area sentuh transparan
  static const double minWidth = 30.0;
  static const double maxWidth = 600.0;
  static const double minHeight = 30.0;       // Minimum height agar tidak error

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

  double _clampHeight(double targetH) {
    // Batasan tinggi opsional, bisa disesuaikan
    return targetH.clamp(minHeight, maxWidth * 2);
  }

  void _updateGeometry(double newW, double newH, Offset newPos) {
    // 1. Pastikan Ukuran tidak melebihi batas container
    if (newW > widget.boundaryWidth) newW = widget.boundaryWidth;
    if (newH > widget.boundaryHeight) newH = widget.boundaryHeight;

    // 2. Hitung Batas Maksimum Posisi X dan Y
    // (Agar tidak keluar dari kanan atau bawah)
    double maxX = widget.boundaryWidth - newW;
    double maxY = widget.boundaryHeight - newH;

    // PROTEKSI MINUS: clamp(min, max)
    // 0.0 artinya tidak boleh minus (kiri/atas)
    // maxX/maxY artinya tidak boleh lewat batas (kanan/bawah)
    double finalX = newPos.dx.clamp(0.0, maxX > 0 ? maxX : 0.0);
    double finalY = newPos.dy.clamp(0.0, maxY > 0 ? maxY : 0.0);

    Offset constrainedPos = Offset(finalX, finalY);

    setState(() {
      w = newW;
      h = newH;
      pos = constrainedPos; // Gunakan posisi yang sudah diamankan

      if (h > 0) aspectRatio = w / h;
    });

    widget.onResize(w, h, constrainedPos);
  }

  @override
  Widget build(BuildContext context) {
    // Offset ini memastikan titik TENGAH area sentuh ada tepat di garis border
    const double offset = -touchTargetSize / 2;

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 1. GAMBAR UTAMA (Geser & Zoom Proposional)
            Positioned.fill(
              child: GestureDetector(
                onScaleStart: (details) {
                  _startW = w;
                  _startH = h;
                  _startPos = pos;
                  _startFocalPoint = details.focalPoint;
                },
                onScaleUpdate: (details) {
                  // Scale Logic (Tetap Proposional saat pinch zoom)
                  double targetW = _startW * details.scale;
                  double newW = _clampWidth(targetW);
                  double newH = newW / aspectRatio;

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
                      fit: BoxFit.fill, // Pastikan FILL agar mengikuti perubahan H & W independen
                    ),
                  ),
                ),
              ),
            ),

            // --- HANDLER SUDUT (Proposional) ---

            // // 2. TOP-LEFT
            // Positioned(
            //   top: offset,
            //   left: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeUpLeft,
            //     onDrag: (delta) {
            //       double changeW = -delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       double newH = targetW / aspectRatio;
            //       double shiftX = targetW - w;
            //       double shiftY = newH - h;
            //       _updateGeometry(targetW, newH, pos - Offset(shiftX, shiftY));
            //     },
            //   ),
            // ),
            //
            // // 3. TOP-RIGHT
            // Positioned(
            //   top: offset,
            //   right: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeUpRight,
            //     onDrag: (delta) {
            //       double changeW = delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       double newH = targetW / aspectRatio;
            //       double shiftY = newH - h;
            //       _updateGeometry(targetW, newH, pos - Offset(0, shiftY));
            //     },
            //   ),
            // ),
            //
            // // 4. BOTTOM-LEFT
            // Positioned(
            //   bottom: offset,
            //   left: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeDownLeft,
            //     onDrag: (delta) {
            //       double changeW = -delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       double newH = targetW / aspectRatio;
            //       double shiftX = targetW - w;
            //       _updateGeometry(targetW, newH, pos - Offset(shiftX, 0));
            //     },
            //   ),
            // ),
            //
            // // 5. BOTTOM-RIGHT
            // Positioned(
            //   bottom: offset,
            //   right: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeDownRight,
            //     onDrag: (delta) {
            //       double changeW = delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       double newH = targetW / aspectRatio;
            //       _updateGeometry(targetW, newH, pos);
            //     },
            //   ),
            // ),
            //
            // // --- HANDLER TENGAH (Independen / Stretch) ---
            //
            // // 6. TOP-CENTER (Ubah Height & Y)
            // Positioned(
            //   top: offset,
            //   left: (w / 2) + offset, // Tengah Horizontal
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeUp,
            //     onDrag: (delta) {
            //       double changeH = -delta.dy;
            //       double targetH = _clampHeight(h + changeH);
            //       double shiftY = targetH - h;
            //       // Lebar (w) tetap, X tetap. Hanya H dan Y berubah.
            //       _updateGeometry(w, targetH, pos - Offset(0, shiftY));
            //     },
            //   ),
            // ),
            //
            // // 7. BOTTOM-CENTER (Ubah Height saja)
            // Positioned(
            //   bottom: offset,
            //   left: (w / 2) + offset, // Tengah Horizontal
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeDown,
            //     onDrag: (delta) {
            //       double changeH = delta.dy;
            //       double targetH = _clampHeight(h + changeH);
            //       // Lebar (w) tetap, Posisi (pos) tetap. Hanya H berubah.
            //       _updateGeometry(w, targetH, pos);
            //     },
            //   ),
            // ),
            //
            // // 8. LEFT-CENTER (Ubah Width & X)
            // Positioned(
            //   top: (h / 2) + offset, // Tengah Vertikal
            //   left: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeLeft,
            //     onDrag: (delta) {
            //       double changeW = -delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       double shiftX = targetW - w;
            //       // Tinggi (h) tetap, Y tetap. Hanya W dan X berubah.
            //       _updateGeometry(targetW, h, pos - Offset(shiftX, 0));
            //     },
            //   ),
            // ),
            //
            // // 9. RIGHT-CENTER (Ubah Width saja)
            // Positioned(
            //   top: (h / 2) + offset, // Tengah Vertikal
            //   right: offset,
            //   child: _buildCornerHandle(
            //     cursor: SystemMouseCursors.resizeRight,
            //     onDrag: (delta) {
            //       double changeW = delta.dx;
            //       double targetW = _clampWidth(w + changeW);
            //       // Tinggi (h) tetap, Posisi (pos) tetap. Hanya W berubah.
            //       _updateGeometry(targetW, h, pos);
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
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        onDrag(details.delta);
      },
      child: MouseRegion(
        cursor: cursor,
        child: Container(
          width: touchTargetSize,
          height: touchTargetSize,
          alignment: Alignment.center,
          color: Colors.transparent,
          child: Container(
            width: handleSize,
            height: handleSize,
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