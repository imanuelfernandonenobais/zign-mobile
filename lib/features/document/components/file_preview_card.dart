import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:zign/common/utils/font.dart'; // Sesuaikan dengan path font utils kamu

class FilePreviewCard extends StatelessWidget {
  final String filePath;
  final DateTime fileDate;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const FilePreviewCard({
    Key? key,
    required this.filePath,
    required this.fileDate,
    this.onDelete,
    this.onTap,
  }) : super(key: key);

  // --- HELPERS ---

  // Mengambil nama file dari path (misal: /storage/.../invoice.pdf -> invoice.pdf)
  String get _fileName => p.basename(filePath);

  // Cek apakah file adalah gambar
  bool get _isImage {
    final ext = p.extension(filePath).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.heic', '.webp'].contains(ext);
  }

  // Format tanggal (misal: 21 Nov 2025 at 09:12 am)
  String get _formattedDate {
    try {
      // Gunakan locale 'id' jika sudah di-init di main.dart, atau default en_US
      return DateFormat('d MMM yyyy').format(fileDate) +
          " at " +
          DateFormat('hh:mm a').format(fileDate).toLowerCase();
    } catch (e) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none, // Agar tombol delete bisa sedikit keluar ('floating')
        children: [
          // --- 1. MAIN CARD CONTAINER ---
          Container(
            width: 280, // Lebar fixed agar proporsional (bisa diubah)
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                // Shadow Ambient (Luas & Halus)
                BoxShadow(
                  color: Colors.grey.shade200.withOpacity(0.6),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
                // Shadow Key (Tajam & Dekat)
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // --- 2. THUMBNAIL / PREVIEW AREA ---
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    height: 180,
                    width: 130, // Rasio mirip kertas A4
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        // Shadow khusus kertas agar terlihat "mengambang"
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildPreviewContent(),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // --- 3. FILE INFO ROW ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon Type Indicator
                    Icon(
                      _isImage ? Icons.image_outlined : Icons.picture_as_pdf_rounded,
                      color: _isImage ? Colors.purple.shade400 : const Color(0xFFE53935),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    // File Name
                    Flexible(
                      child: Text(
                        _fileName,
                        style: AppFont.getFont(
                          scale: AppFontTypeScale.bodyLarge,
                          color: Colors.blueGrey.shade900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // --- 4. DATE TEXT ---
                Text(
                  _formattedDate,
                  style: AppFont.getFont(
                    scale: AppFontTypeScale.caption,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          // --- 5. DELETE BUTTON (Floating Badge) ---
          if (onDelete != null)
            Positioned(
              top: -8,
              right: -8,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: Colors.black.withOpacity(0.15),
                child: InkWell(
                  onTap: onDelete,
                  customBorder: const CircleBorder(),
                  splashColor: Colors.red.withOpacity(0.1),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- CONTENT BUILDER LOGIC ---
  Widget _buildPreviewContent() {
    final file = File(filePath);

    // 1. Handle Image
    if (_isImage) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade100,
            child: const Center(
              child: Icon(Icons.broken_image_rounded, color: Colors.grey),
            ),
          );
        },
      );
    }

    // 2. Handle PDF (Syncfusion)
    // AbsorbPointer digunakan untuk mematikan interaksi sentuh pada PDF Viewer
    // sehingga gestur tap diteruskan ke GestureDetector parent (kartu).
    return AbsorbPointer(
      absorbing: true,
      child: SfPdfViewer.file(
        file,
        // Mematikan elemen UI reader agar terlihat bersih seperti gambar
        canShowScrollHead: false,
        canShowScrollStatus: false,
        enableDoubleTapZooming: false,
        enableTextSelection: false,
        pageLayoutMode: PdfPageLayoutMode.single, // Paksa satu halaman penuh
        initialZoomLevel: 1.0, // Zoom fit width biasanya default
      ),
    );
  }
}