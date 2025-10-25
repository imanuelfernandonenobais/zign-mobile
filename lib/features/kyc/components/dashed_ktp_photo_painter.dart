import 'dart:ui';

import 'package:flutter/material.dart';

class DashedKtpPhotoPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double radius;

  DashedKtpPhotoPainter({
    this.color = Colors.grey,
    this.strokeWidth = 2.0,
    this.dashWidth = 8.0,
    this.dashSpace = 4.0,
    this.radius = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // Buat rounded rectangle
    final RRect rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    // Path untuk rounded rectangle
    final Path path = Path();
    path.addRRect(rect);

    // Custom path untuk dashed line
    double currentLength = 0;
    double totalLength = path.computeMetrics().fold(0.0, (prev, metric) => prev + metric.length);

    // Iterasi sepanjang path untuk menggambar dash
    for (PathMetric metric in path.computeMetrics()) {
      while (currentLength < metric.length) {
        double start = currentLength;
        double end = currentLength + dashWidth;
        if (end > metric.length) {
          end = metric.length; // Pastikan tidak melewati akhir metric
        }

        if (start < end) {
          canvas.drawPath(
            metric.extractPath(start, end),
            paint,
          );
        }
        currentLength += dashWidth + dashSpace;
      }
      currentLength -= metric.length; // Reset currentLength untuk metric selanjutnya
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // Repaint hanya jika properti berubah
    return oldDelegate is! DashedKtpPhotoPainter ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace ||
        oldDelegate.radius != radius;
  }
}