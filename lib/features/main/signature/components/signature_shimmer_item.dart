import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zign/common/skeleton_box.dart';

class SignatureShimmerItem extends StatelessWidget {
  const SignatureShimmerItem({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Row(
          children: [
            const SkeletonBox(
              width: 60,
              height: 80,
              borderRadius: 8,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SkeletonBox(
                    width: 50,
                    height: 20,
                    borderRadius: 6,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      SkeletonBox(
                        width: 14,
                        height: 14,
                        borderRadius: 4,
                      ),
                      SizedBox(width: 8),
                      SkeletonBox(
                        width: 100,
                        height: 14,
                        borderRadius: 4,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: const [
                SkeletonBox(
                  width: 24,
                  height: 24,
                  borderRadius: 4,
                ),
                SizedBox(width: 12),
                SkeletonBox(
                  width: 24,
                  height: 24,
                  borderRadius: 4,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}