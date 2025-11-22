import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/network_image_with_skeleton.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/secure_storage.dart';

class SignatureItem extends StatefulWidget {
  final String coverUrl;
  final String? createdAt;
  final String downloadUrl;

  // Navigasi / Download Mode
  final VoidCallback? onTap;
  final Future<bool> Function()? onRequestPermission;

  // Choose Mode
  final bool chooseMode;       // Apakah sedang mode pilih-pilih?
  final bool isSelected;       // Apakah item ini terpilih?
  final Function(bool)? onSelect; // Callback saat item dipilih

  const SignatureItem({
    Key? key,
    required this.coverUrl,
    required this.createdAt,
    required this.downloadUrl,
    this.onTap,
    this.onRequestPermission,
    this.chooseMode = false, // Default false
    this.isSelected = false, // Default false
    this.onSelect,
  }) : super(key: key);

  @override
  State<SignatureItem> createState() => _SignatureItemState();
}

class _SignatureItemState extends State<SignatureItem> {
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  final Dio _dio = Dio();

  Future<void> _startDownload() async {
    // ... (LOGIC DOWNLOAD SAMA SEPERTI SEBELUMNYA, TIDAK DIUBAH) ...
    if (widget.onRequestPermission != null) {
      final hasPermission = await widget.onRequestPermission!();
      if (!hasPermission) return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      final token = await SecureStorage().read(AppConstants.ACCESS_TOKEN);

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

      await _dio.download(
        widget.downloadUrl,
        savePath,
        options: Options(
          headers: {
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("File saved to $savePath")),
        );
      }
    } catch (e) {
      debugPrint("Download Error: $e");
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

    // Warna border aktif jika terpilih
    final borderColor = widget.isSelected && widget.chooseMode
        ? Colors.blue.shade400
        : Colors.grey.shade200;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.isSelected && widget.chooseMode
            ? Colors.blue.shade50 // Sedikit tint biru jika terpilih
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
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
          // LOGIC ON TAP BERUBAH DISINI
          onTap: widget.chooseMode
              ? () {
            // Jika choose mode, panggil fungsi select toggle
            if (widget.onSelect != null) {
              widget.onSelect!(!widget.isSelected);
            }
          }
              : widget.onTap, // Jika normal, panggil onTap biasa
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
                            style: AppFont.getFont(scale: AppFontTypeScale.caption),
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

                // 3. ACTION AREA (SWITCH ANTARA DOWNLOAD ATAU RADIO BUTTON)
                if (widget.chooseMode) ...[
                  // --- TAMPILAN MODE PILIH (RADIO BUTTON) ---
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isSelected
                            ? Colors.blue.shade600
                            : Colors.transparent,
                        border: Border.all(
                          color: widget.isSelected
                              ? Colors.blue.shade600
                              : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      child: widget.isSelected
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  ),
                ] else ...[
                  // --- TAMPILAN MODE NORMAL (DOWNLOAD & CHEVRON) ---
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_isDownloading)
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: CircularProgressIndicator(
                                  value: _downloadProgress,
                                  strokeWidth: 3,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                                ),
                              ),
                            Material(
                              color: Colors.transparent,
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  _isDownloading ? Icons.stop_rounded : Icons.file_download_outlined,
                                  color: _isDownloading ? Colors.blue.shade600 : Colors.grey.shade600,
                                  size: 22,
                                ),
                                tooltip: 'Download Document',
                                splashRadius: 20,
                                onPressed: _isDownloading ? () {} : _startDownload,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade400,
                        size: 24,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}