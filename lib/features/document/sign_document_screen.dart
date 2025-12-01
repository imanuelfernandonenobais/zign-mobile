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

  double _pdfWidgetWidth = 0;
  double _pdfWidgetHeight = 0;
  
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
                          return LayoutBuilder(
                              builder: (context, constraints) {
                                // Simpan lebar asli widget PDF ke variabel global/state
                                // Ini PENTING karena constraints.maxWidth < MediaQuery.of(context).size.width
                                _pdfWidgetWidth = constraints.maxWidth;
                                _pdfWidgetHeight = constraints.maxHeight; // Simpan juga tingginya jika perlu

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
                                        boundaryWidth: _pdfWidgetWidth ?? MediaQuery.of(context).size.width,
                                        boundaryHeight: _pdfWidgetHeight ?? MediaQuery.of(context).size.height,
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
                              }
                          );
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
    // 1. Validasi
    // Pastikan _pdfWidgetWidth sudah terisi dari LayoutBuilder
    if (_loadedDocument == null || _pageSize == null || _selectedSignature == null || _pdfWidgetWidth == null) {
      debugPrint("Data belum siap. Pastikan LayoutBuilder sudah berjalan.");
      return;
    }

    // ============================================================
    // SETTING
    // ============================================================
    // Harus sama dengan properti 'pageSpacing' di widget SfPdfViewer (Default 8.0)
    const double kPdfPageSpacing = 8.0;
    // True jika backend butuh koordinat Y dari Bawah (Standard PDF)
    const bool calculateYFromBottom = true;

    // ============================================================
    // A. HITUNG UKURAN GAMBAR SIGNATURE (PIXEL)
    // ============================================================
    final double boxW = _signatureWidth;
    final double boxH = _signatureHeight;
    final double imgW = _signatureOriginalWidth;
    final double imgH = _signatureOriginalHeight;

    // Logika BoxFit.contain
    final double scaleX = boxW / imgW;
    final double scaleY = boxH / imgH;
    final double scale = (scaleX < scaleY) ? scaleX : scaleY;

    final double actualImgW = imgW * scale;
    final double actualImgH = imgH * scale;

    // Offset centering gambar dalam kotak pink
    final double offsetX = (boxW - actualImgW) / 2;
    final double offsetY = (boxH - actualImgH) / 2;

    // ============================================================
    // B. HITUNG UKURAN HALAMAN & GAP (PIXEL)
    // ============================================================
    final double zoomLevel = _pdfViewerController.zoomLevel;

    // GUNAKAN LEBAR DARI LAYOUT BUILDER (Bukan Screen Width!)
    final double viewerWidth = _pdfWidgetWidth!;

    // Ukuran Asli PDF (Points) - Dari Metadata PDF
    final double pdfOriginalWidth = _pageSize!.width;
    final double pdfOriginalHeight = _pageSize!.height;
    final double pdfAspectRatio = pdfOriginalWidth / pdfOriginalHeight;

    // Lebar & Tinggi Halaman saat dirender di HP
    // Asumsi: SfPdfViewer merender "Fit Width" secara default
    final double renderedPageWidth = viewerWidth * zoomLevel;
    final double renderedPageHeight = renderedPageWidth / pdfAspectRatio;

    // GAP/SPASI ANTAR HALAMAN (Ini biang keroknya!)
    // Gap ini ikut membesar saat di-zoom
    final double renderedPageGap = kPdfPageSpacing * zoomLevel;

    // Tinggi total 1 blok (Kertas Putih + Spasi Abu-abu di bawahnya)
    final double renderedPageTotalBlock = renderedPageHeight + renderedPageGap;

    // ============================================================
    // C. POSISI ABSOLUT & DETEKSI HALAMAN
    // ============================================================
    final double scrollY = _pdfViewerController.scrollOffset.dy;
    final double scrollX = _pdfViewerController.scrollOffset.dx;

    // Posisi Y Mutlak (Scroll + Posisi Widget + Offset Gambar)
    final double absoluteY = scrollY + _signaturePosition.dy + offsetY;
    final double absoluteX = scrollX + _signaturePosition.dx + offsetX;

    // Tentukan Index Halaman (0, 1, 2...)
    // Rumus: Total Y dibagi (Tinggi Halaman + Gap)
    final int pageIndex = (absoluteY / renderedPageTotalBlock).floor();

    // Hitung Y Relatif di dalam halaman tersebut (Pixel)
    // Rumus: Y Mutlak - (Jumlah halaman * Tinggi Blok)
    double yInPagePixel = absoluteY - (pageIndex * renderedPageTotalBlock);

    // PROTEKSI GAP:
    // Jika user menaruh TTD di area abu-abu (gap), paksa naik ke batas bawah kertas
    if (yInPagePixel > renderedPageHeight) {
      debugPrint("Warning: Signature di area gap. Dipaksa ke batas bawah.");
      yInPagePixel = renderedPageHeight - actualImgH;
    }
    if (yInPagePixel < 0) yInPagePixel = 0;

    // ============================================================
    // D. KONVERSI KE PDF POINTS (MURNI)
    // ============================================================
    // Scale Factor: Konversi dari Pixel Layar ke Point PDF
    final double scaleFactorW = pdfOriginalWidth / renderedPageWidth;
    final double scaleFactorH = pdfOriginalHeight / renderedPageHeight;

    final double xPoint = absoluteX * scaleFactorW;
    final double wPoint = actualImgW * scaleFactorW;
    final double hPoint = actualImgH * scaleFactorH;

    // Y Point (Default: Dari Atas / Top-Left)
    double yPoint = yInPagePixel * scaleFactorH;

    // ============================================================
    // E. FLIP Y (JIKA DIPERLUKAN BACKEND)
    // ============================================================

    if (calculateYFromBottom) {
      // Koordinat (0,0) PDF ada di Kiri Bawah.
      // Rumus: Tinggi Asli PDF - Posisi Y - Tinggi Gambar
      yPoint = pdfOriginalHeight - yPoint - hPoint;
    }

    // Debugging Log
    debugPrint("------------------------------------------");
    debugPrint("Page Index      : ${pageIndex + 1}");
    debugPrint("Viewer Width    : $viewerWidth (Screen: ${MediaQuery.of(context).size.width})");
    debugPrint("Gap per Page    : $renderedPageGap px");
    debugPrint("Y in Page (Px)  : $yInPagePixel / $renderedPageHeight");
    debugPrint("--- FINAL PDF POINTS ---");
    debugPrint("X: ${xPoint.toStringAsFixed(2)}, Y: ${yPoint.toStringAsFixed(2)}");
    debugPrint("W: ${wPoint.toStringAsFixed(2)}, H: ${hPoint.toStringAsFixed(2)}");
    debugPrint("------------------------------------------");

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