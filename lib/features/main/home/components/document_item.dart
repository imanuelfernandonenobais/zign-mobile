import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zign/common/utils/font.dart'; // Sesuaikan import kamu
import 'package:zign/common/widgets/network_image_with_skeleton.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/secure_storage.dart'; // Sesuaikan import kamu

class DocumentItem extends StatefulWidget {
  final String coverUrl;
  final String status;
  final String? createdAt;
  final String downloadUrl; // URL file PDF/Doc
  final VoidCallback? onTap;

  // Callback untuk meminta permission dari Parent Widget
  // Return true jika granted, false jika denied
  final Future<bool> Function()? onRequestPermission;

  const DocumentItem({
    Key? key,
    required this.coverUrl,
    required this.status,
    required this.createdAt,
    required this.downloadUrl,
    this.onTap,
    this.onRequestPermission,
  }) : super(key: key);

  @override
  State<DocumentItem> createState() => _DocumentItemState();
}

class _DocumentItemState extends State<DocumentItem> {
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  final Dio _dio = Dio();

  // --- LOGIC DOWNLOAD ---
  // Pastikan import ini ada
// import 'package:dio/dio.dart';

  Future<void> _startDownload() async {
    // 1. Cek Permission (Sama seperti sebelumnya)
    if (widget.onRequestPermission != null) {
      final hasPermission = await widget.onRequestPermission!();
      if (!hasPermission) return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      // --- BAGIAN BARU: AMBIL TOKEN ---
      final token = await SecureStorage().read(AppConstants.ACCESS_TOKEN);

      // 2. Tentukan Lokasi Simpan (Sama seperti sebelumnya)
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final fileName = "doc_${DateTime.now().millisecondsSinceEpoch}.pdf";
      final savePath = "${directory?.path}/$fileName";

      // 3. Eksekusi Download dengan HEADER
      await _dio.download(
        widget.downloadUrl,
        savePath,
        // --- TAMBAHKAN OPTIONS DISINI ---
        options: Options(
          headers: {
            // Standar API biasanya pakai 'Bearer', sesuaikan dengan backend kamu
            "Authorization": "Bearer $token",
          },
        ),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      // 4. Sukses
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("File saved to $savePath")),
        );
      }
    } catch (e) {
      debugPrint("Download Error: $e");

      // Handle jika error karena 401 (Unauthorized) / Token Expired
      if (e is DioException && e.response?.statusCode == 401) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Sesi habis, silakan login ulang")),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Download Gagal")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _downloadProgress = 0.0;
        });
      }
    }
  }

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
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.status),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.status.toUpperCase(),
                              style: AppFont.getFont(
                                scale: AppFontTypeScale.caption,
                                color: _getStatusTextColor(widget.status),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
                    // --- DOWNLOAD BUTTON WITH PROGRESS ---
                    // Stack digunakan untuk menumpuk CircularProgressIndicator
                    // di posisi yang sama dengan IconButton
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Circular Indicator (Hanya muncul saat downloading)
                        if (_isDownloading)
                          SizedBox(
                            width: 32, // Sesuaikan ukuran lingkaran
                            height: 32,
                            child: CircularProgressIndicator(
                              value: _downloadProgress,
                              // Determinate (sesuai progress)
                              strokeWidth: 3,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.blue.shade600),
                            ),
                          ),

                        // Icon Button
                        Material(
                          color: Colors.transparent,
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            // Ubah icon saat downloading (opsional, bisa tetap download icon)
                            icon: Icon(
                              _isDownloading ? Icons.stop_rounded : Icons
                                  .file_download_outlined,
                              color: _isDownloading
                                  ? Colors.blue.shade600
                                  : Colors.grey.shade600,
                              size: 22,
                            ),
                            tooltip: 'Download Document',
                            splashRadius: 20,
                            onPressed: _isDownloading
                                ? () {
                              // Logic cancel download kalau mau ditambahin
                            }
                                : _startDownload, // Jalankan fungsi download
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 4),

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