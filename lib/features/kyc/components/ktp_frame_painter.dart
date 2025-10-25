import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zign/common/core/constants/app_colors.dart';

class KtpFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double w = size.width;
    double h = size.height;
    double r = 8;

    double lineLength = 20;

    Paint redPaint = Paint()
      ..color = AppColors.black1
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    RRect fullRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h),
      Radius.circular(r),
    );

    Path cornersPath = Path();

    // Top-Left Corner
    cornersPath.moveTo(0, lineLength);
    cornersPath.lineTo(0, r);
    cornersPath.arcTo(Rect.fromCircle(center: Offset(r, r), radius: r), pi, pi / 2, false);
    cornersPath.lineTo(lineLength, 0);

    // Top-Right Corner
    cornersPath.moveTo(w - lineLength, 0);
    cornersPath.lineTo(w - r, 0);
    cornersPath.arcTo(Rect.fromCircle(center: Offset(w - r, r), radius: r), -pi / 2, pi / 2, false);
    cornersPath.lineTo(w, lineLength);

    // Bottom-Left Corner
    cornersPath.moveTo(0, h - lineLength);
    cornersPath.lineTo(0, h - r);
    cornersPath.arcTo(Rect.fromCircle(center: Offset(r, h - r), radius: r), pi, -pi / 2, false);
    cornersPath.lineTo(lineLength, h);

    // Bottom-Right Corner
    cornersPath.moveTo(w - lineLength, h);
    cornersPath.lineTo(w - r, h);
    cornersPath.arcTo(Rect.fromCircle(center: Offset(w - r, h - r), radius: r), pi / 2, -pi / 2, false);
    cornersPath.lineTo(w, h - lineLength);

    canvas.drawPath(cornersPath, redPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}