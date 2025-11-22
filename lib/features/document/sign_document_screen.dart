import 'dart:io';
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
                    if(widget.signInitData.isSigned == false)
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
                                      setState(() {
                                        _selectedSignatureId = chooseResult["signatureId"];
                                        _selectedSignature = bytes;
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
    // 1. Validasi Dokumen
    if (_loadedDocument == null) return;

    // 2. Data Halaman
    int currentPage = _pdfViewerController.pageNumber;
    int totalPages = _loadedDocument!.pages.count;
    if (currentPage > totalPages) currentPage = totalPages;
    if (currentPage < 1) currentPage = 1;
    int pageIndex = currentPage - 1;

    // Ukuran PDF Asli
    Size pdfPageSize = _loadedDocument!.pages[pageIndex].size;

    // 3. Data Layar & Zoom
    final double zoomLevel = _pdfViewerController.zoomLevel;
    final double pdfRenderWidth = MediaQuery.of(context).size.width;

    // Hitung Tinggi visual
    final double pdfAspectRatio = pdfPageSize.height / pdfPageSize.width;
    final double pdfRenderHeight = pdfRenderWidth * pdfAspectRatio;

    // 4. Hitung Posisi Relatif Visual
    double screenXTotal = _signaturePosition.dx + _pdfViewerController.scrollOffset.dx;
    double screenYTotal = _signaturePosition.dy + _pdfViewerController.scrollOffset.dy;

    double currentVisualPageHeight = pdfRenderHeight * zoomLevel;
    double yInCurrentVisualPage = screenYTotal % currentVisualPageHeight;

    // 5. KONVERSI DASAR (Proportional)
    double xPercentage = screenXTotal / (pdfRenderWidth * zoomLevel);
    double rawServerX = xPercentage * pdfPageSize.width;

    double distanceFromBottomVisual = currentVisualPageHeight - yInCurrentVisualPage - _signatureHeight;
    double yPercentage = distanceFromBottomVisual / currentVisualPageHeight;
    double rawServerY = yPercentage * pdfPageSize.height;

    // 6. --- PENYESUAIAN OFFSET (PRECISE) ---
    // X: 408.3 - 382.32 = 25.98
    // Y: 80 - 63.77 = 16.23

    double xOffsetCorrection = 25.5;
    double yOffsetCorrection = 16.23;

    double finalServerX = rawServerX + xOffsetCorrection;
    double finalServerY = rawServerY + yOffsetCorrection;
    // -------------------------------------------------

    // Hitung Dimensi W & H
    double widthRatio = pdfPageSize.width / (pdfRenderWidth * zoomLevel);
    double heightRatio = pdfPageSize.height / (pdfRenderHeight * zoomLevel);

    double finalServerW = _signatureWidth * widthRatio;
    double finalServerH = _signatureHeight * heightRatio;

    // Debug Log
    debugPrint("=== FINAL COORDINATES (PRECISE) ===");
    debugPrint("Raw X: $rawServerX + $xOffsetCorrection = $finalServerX");
    debugPrint("Raw Y: $rawServerY + $yOffsetCorrection = $finalServerY");
    debugPrint("=====================================");

    context.read<DocumentBloc>().add(SignDocumentEvent(
        documentId: widget.signInitData.documentId,
        signId: _selectedSignatureId ?? "",
        coordinateX: finalServerX,
        coordinateY: finalServerY,
        signWidth: 50,
        signHeight: 76,
        page: currentPage
    ));
  }
}