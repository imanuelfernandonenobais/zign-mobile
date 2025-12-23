import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class Skeleton extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;

  // Constructor untuk bentuk Kotak (dengan radius sudut opsional)
  const Skeleton.rect({
    super.key,
    this.width = double.infinity,
    required this.height,
    double borderRadius = 12,
  }) : shapeBorder = const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)));

  // Constructor untuk bentuk Lingkaran (misal: Avatar)
  const Skeleton.circle({
    super.key,
    required double size,
  }) : width = size,
        height = size,
        shapeBorder = const CircleBorder();

  @override
  Widget build(BuildContext context) {
    // Menggunakan warna base dan highlight yang sama dengan komponen gambar Anda
    // agar konsisten.
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          color: Colors.white, // Warna dummy yang akan kena efek shimmer
          shape: shapeBorder,
        ),
      ),
    );
  }
}