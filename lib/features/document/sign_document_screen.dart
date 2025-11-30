import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/document/bloc/document_bloc.dart';
import 'package:zign/features/document/bloc/document_event.dart';
import 'package:zign/features/document/bloc/document_state.dart';
import 'dart:typed_data';
import 'package:zign/features/document/components/signature_overlay.dart';
import 'package:zign/features/main/signature/bloc/signature_bloc.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class SignInitData {
  final String documentUrl;
  final String documentId;
  final String? signatureUrl;
  final bool? isSigned;
  SignInitData({required this.documentUrl , required this.documentId , this.signatureUrl , this.isSigned = false});
}

class SignDocumentScreen extends StatefulWidget {
  final SignInitData signInitData;
  const SignDocumentScreen({required this.signInitData});
  @override
  State<SignDocumentScreen> createState(){
    return _SignDocumentScreenState();
  }
}
class _SignDocumentScreenState extends State<SignDocumentScreen> {
  bool newFile = false;
  Uint8List? _selectedSignature;
  String? _selectedSignatureId;
  late Future<File?> _loadDocFuture;
  final PdfViewerController _pdfViewerController = PdfViewerController();
  PdfDocument? _loadedDocument;
  Size? _pageSize;
  Offset _signaturePosition = const Offset(0, 0);

  double _signatureWidth = 75;
  double _signatureHeight = 65;

  
  double _signatureOriginalWidth = 1;
  double _signatureOriginalHeight = 1;
  Future<File?> _loadDocument() async {
    try {
      final tempDir = await getTemporaryDirectory();

      final fileName = "${widget.signInitData.documentId}.pdf";
      final filePath = "${tempDir.path}/$fileName";

      final dio = Dio();
      final token = await SecureStorage().read(AppConstants.ACCESS_TOKEN);
      print("DOCUMENT URL : ${widget.signInitData.documentUrl}");
      await dio.download(
        widget.signInitData.documentUrl,
        filePath,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      debugPrint("Download success");
      return File(filePath);

    } catch (e) {
      debugPrint("Error loading PDF: $e");
      return null;
    }
  }
  @override
  void initState() {
    super.initState();
    print("doc uri : ${widget.signInitData.documentUrl}");
    print("IS SIGNED : ${widget.signInitData.isSigned}");
    _loadDocFuture = _loadDocument();
  }
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
        create: (context) => getIt<DocumentBloc>(),
        child: BlocListener<DocumentBloc, DocumentState>(
          listener: (buildContext, state) {
            if(state.loading.status == ProcessingStatus.processing){
              BottomSheetDialogStatus.show(
                context,
                icon: getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
                titleText: Text(
                  loc?.signDocumentLoadingTitle ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                ),
                subtitleText: Text(
                  loc?.signDocumentLoadingDesc ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
                )
              );
            } else if(state.loading.status == ProcessingStatus.success){
              context.pop();
              context.pop(true);
            } else if(state.loading.status == ProcessingStatus.failure){
              BottomSheetDialogStatus.dismiss(context);
              BottomSheetDialogStatus.show(
                context,
                icon: getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
                titleText: Text(
                  loc?.signDocumentFailedTitle ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                  textAlign: TextAlign.center,
                ),
                subtitleText: Text(
                  loc?.signDocumentFailedDesc ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                  textAlign: TextAlign.center,
                ),
                primaryButton: CustomButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  text : loc?.retry ?? ""
                )
              );
            }
          },
          child: BlocBuilder<DocumentBloc, DocumentState>(
            builder: (context, state) {
              return BasePage(
                safeTop: false,
                hideAppBar: true,
                safeBottom: true,
                backButtonColor: AppColors.primaryColor,
                titleColor: AppColors.primaryColor,
                title: loc?.signDocTitle ?? "",
                child: Column(
                  children: [

                    Container(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).viewPadding.top + 10,
                          bottom: 10,
                          left: 20,
                          right: 20
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => context.pop(),
                            child: const Icon(Icons.arrow_back, color: AppColors.primaryColor),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child : Text(
                              loc?.signDocTitle ?? "",
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor
                              ),
                            )
                          ),
                        ],
                      ),
                    ),


                    Expanded(
                      child: FutureBuilder<File?>(
                        future: _loadDocFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 16),
                                  Text("Loading the document..."),
                                ],
                              ),
                            );
                          }


                          if (snapshot.hasError || snapshot.data == null) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                                  const SizedBox(height: 16),
                                  const Text("Failed to fetch the document"),
                                  const SizedBox(height: 8),
                                  TextButton(
                                      onPressed: () {
                                        setState(() {

                                          _loadDocFuture = _loadDocument();
                                        });
                                      },
                                      child: const Text("Coba Lagi")
                                  )
                                ],
                              ),
                            );
                          }
                          return Stack(
                            children: [
                              SfPdfViewer.file(
                                snapshot.data!,
                                controller: _pdfViewerController,
                                enableDoubleTapZooming: true,
                                canShowScrollHead: true,
                                canShowScrollStatus: true,
                                onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                                  _loadedDocument = details.document;
                                  _pageSize = details.document.pages[0].size;
                                },
                              ),
                              if(widget.signInitData.isSigned == false && _selectedSignature != null)
                                SignatureOverlay(
                                  image: _selectedSignature!,
                                  position: _signaturePosition,
                                  width: _signatureWidth,
                                  height: _signatureHeight,
                                  originalWidth: _signatureOriginalWidth,
                                  onMove: (p) {
                                    setState(() => _signaturePosition = p);
                                  },
                                  onResize: (newW, newH, newPos) {
                                    setState(() {
                                      _signatureWidth = newW;
                                      _signatureHeight = newH;
                                      _signaturePosition = newPos;
                                    });
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 16,

                          bottom: MediaQuery.of(context).viewPadding.bottom + 16
                      ),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, -4),
                            )
                          ]
                      ),
                      child: Row(
                        children: [
                          Expanded(
                              flex: 1,
                              child: CustomButton(
                                onPressed: () async {
                                  final chooseResult = await context.pushNamed("chooseSignatureScreen");
                                  if(chooseResult != null && chooseResult is Map){
                                    final signaturePath = chooseResult["signaturePath"];
                                    final file = File(signaturePath);
                                    Uint8List bytes = await file.readAsBytes();

                                    final ui.Image decodedImage = await decodeImageFromList(bytes);

                                    double imgW = decodedImage.width.toDouble();
                                    double imgH = decodedImage.height.toDouble();

                                    setState(() {
                                      _selectedSignatureId = chooseResult["signatureId"];
                                      _selectedSignature = bytes;

                                      _signatureOriginalWidth = imgW;
                                      _signatureOriginalHeight = imgH;

                                      double baseWidth = 100.0;

                                      _signatureWidth = baseWidth;
                                      _signatureHeight = baseWidth * (imgH / imgW);

                                      _signaturePosition = const Offset(100, 100);
                                    });
                                  }
                                },
                                text : loc?.singingDocumentChoose ?? "",
                                buttonType: CustomButtonType.Secondary,
                                borderColor: AppColors.primaryColor,
                                textColor: AppColors.primaryColor,
                              )
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                              flex: 1,
                              child: CustomButton(
                                isEnabled: _selectedSignature != null,
                                onPressed: (){
                                  _applyDigitalSignature(context);
                                },
                                text : loc?.signingDocumentText ?? "",
                              )
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
    );
  }
  void _applyDigitalSignature(BuildContext context) {
    // 1. Validasi Data
    if (_loadedDocument == null || _pageSize == null || _selectedSignature == null) {
      debugPrint("Data dokumen atau signature belum siap");
      return;
    }

    // ============================================================
    // KONFIGURASI PENTING
    // ============================================================
    // Syncfusion biasanya memiliki gap default sekitar 8 logical pixel antar halaman
    const double kPdfPageSpacing = 8.0;

    // Apakah backend butuh Y dari bawah (Standard PDF)? Set true.
    // Jika backend butuh Y dari atas (seperti koordinat layar/CSS)? Set false.
    const bool calculateYFromBottom = true;

    // ============================================================
    // A. HITUNG UKURAN & POSISI SIGNATURE DI LAYAR (PIXEL)
    // ============================================================
    final double boxW = _signatureWidth;
    final double boxH = _signatureHeight;
    final double imgW = _signatureOriginalWidth;
    final double imgH = _signatureOriginalHeight;

    // Hitung aspect ratio agar "Contain" di dalam kotak
    final double scaleX = boxW / imgW;
    final double scaleY = boxH / imgH;
    final double scale = (scaleX < scaleY) ? scaleX : scaleY;

    final double actualImgW = imgW * scale;
    final double actualImgH = imgH * scale;

    // Offset centering gambar di dalam kotak pink
    final double offsetX = (boxW - actualImgW) / 2;
    final double offsetY = (boxH - actualImgH) / 2;

    // ============================================================
    // B. HITUNG DIMENSI HALAMAN PDF SAAT DI-RENDER (PIXEL)
    // ============================================================
    final double zoomLevel = _pdfViewerController.zoomLevel;
    final double screenWidth = MediaQuery.of(context).size.width;

    // Lebar Halaman (Rendered)
    final double renderedPageWidth = screenWidth * zoomLevel;

    // Ambil Ukuran Asli PDF (Points)
    final double pdfOriginalWidth = _pageSize!.width;
    final double pdfOriginalHeight = _pageSize!.height;

    // Hitung Tinggi Halaman (Rendered) berdasarkan rasio asli
    final double pdfAspectRatio = pdfOriginalWidth / pdfOriginalHeight;
    final double renderedPageHeight = renderedPageWidth / pdfAspectRatio;

    // Hitung Gap/Spasi antar halaman yang ikut terkena zoom
    final double renderedPageGap = kPdfPageSpacing * zoomLevel;

    // Tinggi total satu blok halaman (Halaman + Gap bawahnya)
    final double renderedPageTotalBlock = renderedPageHeight + renderedPageGap;

    // ============================================================
    // C. HITUNG POSISI ABSOLUT & TENTUKAN HALAMAN
    // ============================================================
    final double scrollY = _pdfViewerController.scrollOffset.dy;
    final double scrollX = _pdfViewerController.scrollOffset.dx;

    // Posisi Y absolut pixel dari ujung paling atas scroll view
    // Ditambah offsetY (karena gambar mungkin di tengah kotak pink)
    final double absoluteY = scrollY + _signaturePosition.dy + offsetY;

    // Posisi X absolut pixel
    final double absoluteX = scrollX + _signaturePosition.dx + offsetX;

    // Tentukan Index Halaman
    // Kita bagi total Y dengan (Tinggi Halaman + Gap)
    final int pageIndex = (absoluteY / renderedPageTotalBlock).floor();

    // Hitung Y relative di dalam halaman tersebut (Pixel, dari ATAS halaman)
    // Rumus: Total Y - (Jumlah Halaman Sebelumnya * Tinggi Blok per halaman)
    double yInPagePixel = absoluteY - (pageIndex * renderedPageTotalBlock);

    // PROTEKSI: Jika user menaruh ttd tepat di celah abu-abu (Gap)
    // Kita paksa masuk ke batas bawah halaman
    if (yInPagePixel > renderedPageHeight) {
      yInPagePixel = renderedPageHeight - actualImgH;
    }
    if (yInPagePixel < 0) yInPagePixel = 0;

    // ============================================================
    // D. KONVERSI KE PDF POINTS (MURNI)
    // ============================================================
    // Scale Factor: 1 Pixel Layar = Berapa Point PDF?
    final double scaleFactorW = pdfOriginalWidth / renderedPageWidth;
    final double scaleFactorH = pdfOriginalHeight / renderedPageHeight;

    final double xPoint = absoluteX * scaleFactorW;
    final double wPoint = actualImgW * scaleFactorW;
    final double hPoint = actualImgH * scaleFactorH;

    // Y Point (Dari Atas/Top-Left)
    double yPoint = yInPagePixel * scaleFactorH;

    // ============================================================
    // E. FLIP Y COORDINATE (JIKA DIPERLUKAN)
    // ============================================================
    // PDF standard (iText, PDFLib, Dart PDF) titik 0,0 ada di kiri BAWAH.
    // Sedangkan Layar HP titik 0,0 ada di kiri ATAS.
    // Jadi kita harus membalik Y nya.

    if (calculateYFromBottom) {
      // Rumus: Tinggi Halaman - Posisi Y dari Atas - Tinggi Tanda Tangan
      yPoint = pdfOriginalHeight - yPoint - hPoint;
    }

    debugPrint("=== HASIL KALKULASI PRESISI ===");
    debugPrint("Page Index      : ${pageIndex + 1}");
    debugPrint("Zoom Level      : $zoomLevel");
    debugPrint("Rendered Gap    : $renderedPageGap px");
    debugPrint("--- Koordinat PDF Points ---");
    debugPrint("X Point         : ${xPoint.toStringAsFixed(2)}");
    debugPrint("Y Point         : ${yPoint.toStringAsFixed(2)} (${calculateYFromBottom ? 'From Bottom' : 'From Top'})");
    debugPrint("W Point         : ${wPoint.toStringAsFixed(2)}");
    debugPrint("H Point         : ${hPoint.toStringAsFixed(2)}");

    // Kirim data ini ke Bloc
    context.read<DocumentBloc>().add(SignDocumentEvent(
        documentId: widget.signInitData.documentId,
        signId: _selectedSignatureId ?? "",
        page: pageIndex + 1,
        coordinateX: xPoint,
        coordinateY: yPoint,
        signWidth: wPoint,
        signHeight: hPoint,
    ));
  }
}