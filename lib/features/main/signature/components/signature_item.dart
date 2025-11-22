import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zign/common/utils/font.dart'; // Sesuaikan import kamu
import 'package:zign/common/widgets/network_image_with_skeleton.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/secure_storage.dart'; // Sesuaikan import kamu

class SignatureItem extends StatefulWidget {
  final String coverUrl;
  final String? createdAt;
  final VoidCallback? onTap;

  // Callback untuk meminta permission dari Parent Widget
  // Return true jika granted, false jika denied

  const SignatureItem({
    Key? key,
    required this.coverUrl,
    required this.createdAt,
    this.onTap,
  }) : super(key: key);

  @override
  State<SignatureItem> createState() => _SignatureItemState();
}

class _SignatureItemState extends State<SignatureItem> {

  // --- HELPERS UI ---
  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'DRAFT':
        return Colors.orange.withOpacity(0.1);
      case 'SIGNED':
        return Colors.green.withOpacity(0.1);
      default:
        return Colors.blue.withOpacity(0.1);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toUpperCase()) {
      case 'DRAFT':
        return Colors.orange.shade800;
      case 'SIGNED':
        return Colors.green.shade800;
      default:
        return Colors.blue.shade800;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return '-';
    }
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return DateFormat('HH:mm').format(date);
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = _formatDate(widget.createdAt);
    final timeStr = _formatTime(widget.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // 1. Cover Image
                Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: NetworkImageWithSkeleton(imageUrl: widget.coverUrl),
                  ),
                ),

                const SizedBox(width: 16),

                // 2. Informasi Tengah
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 14,
                              color: Colors.grey.shade500),
                          const SizedBox(width: 6),
                          Text(
                            dateStr,
                            style: AppFont.getFont(
                                scale: AppFontTypeScale.caption),
                          ),
                          if (timeStr.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              "•  $timeStr",
                              style: AppFont.getFont(
                                scale: AppFontTypeScale.caption,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. Action Buttons (Download & Chevron)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                      size: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}