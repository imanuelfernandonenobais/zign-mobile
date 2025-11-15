import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'dart:ui' as img;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/constants/app_constants.dart';
import 'package:zign/common/core/utils/assets_id.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/features/kyc/components/ktp_frame_painter.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

import '../../common/dashed_painter.dart';
import 'components/shutter_button.dart';

class KtpVerifyScreen extends StatefulWidget {
  const KtpVerifyScreen({super.key});

  @override
  State<KtpVerifyScreen> createState() => _KtpVerifyScanState();
}

class _KtpVerifyScanState extends State<KtpVerifyScreen> with WidgetsBindingObserver , TickerProviderStateMixin {
  bool _isCameraPermissionGranted = false;
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  bool _changeToCamera = false;

  Offset? _focusPoint;
  late AnimationController _focusAnimationController;
  late Animation<double> _focusAnimation;

  String croppedKtpImagePath = ""; // Untuk crop KTP penuh
  String croppedSignatureImagePath = ""; // Untuk crop tanda tangan
  String fullImagePath = "";
  //late final KycBloc _kycBloc;

  @override
  void initState() {
    super.initState();
    //_kycBloc = getIt<KycBloc>();
    _initializeTouchToFocusVariables();
    WidgetsBinding.instance.addObserver(this);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _checkAndRequestCameraPermission();
    // });
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _focusAnimationController.dispose();
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed &&
        _isCameraPermissionGranted &&
        croppedKtpImagePath.isEmpty) {
      _initializeCamera();
    }
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      //context.read<KycBloc>().add(KycKtpPollingResumedEvent());
    } else if (state == AppLifecycleState.paused) {
      //context.read<KycBloc>().add(KycKtpPollingPausedEvent());
    }

  }
  // Touch to focus utilities
  void _initializeTouchToFocusVariables(){
    _focusAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _focusAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _focusAnimationController,
        curve: Curves.easeOut,
      ),
    );
    _focusAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _focusPoint = null;
          });
        }
      }
    });
  }
  // Permission utilities
  Future<void> _checkAndRequestCameraPermission({bool fromIntroduction = true}) async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      setState(() {
        _isCameraPermissionGranted = true;
      });
      if(fromIntroduction){
        setState(() {
          _changeToCamera = true;
        });
        _initializeCamera();
      } else {
        _initializeCamera();
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) _showPermissionRejectedSheet();
    } else {
      if (mounted) _showPermissionRequestDialog(context);
    }
  }

  void _showPermissionRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.white,
          shape : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child : _buildDialogForPermissionRequest(context)
        );
      },
    );
  }

  Widget _buildDialogForPermissionRequest(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.center,
            child : Icon(
              Icons.camera_alt,
              color: AppColors.primaryColor,
              size: 100,
            )
          ),
          const SizedBox(height : 16),
          Text(
            loc?.cameraPermissionTitle ?? "",
            style: AppFont.getFont(scale: AppFontTypeScale.titleDefault),
          ),
          const SizedBox(height: 10),
          Text(
            loc?.cameraPermissionDesc ?? "",
            style: AppFont.getFont(scale: AppFontTypeScale.bodySmall),
          ),
          const SizedBox(height : 16),
          // ElevatedButton(
          //   onPressed: () async {
          //     Navigator.of(context).pop();
          //     _handlePermissionRequest();
          //   },
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: AppColors.gray5.withValues(alpha : 0.16),
          //     foregroundColor: Colors.white,
          //     disabledBackgroundColor: AppColors.gray2,
          //     disabledForegroundColor: AppColors.gray3,
          //     padding: const EdgeInsets.symmetric(vertical: 13),
          //     minimumSize: Size(double.infinity , 0),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(100),
          //     ),
          //     splashFactory: InkRipple.splashFactory,
          //   ),
          //   child: Text(loc?.cameraPermissionEnable ?? "" , style : AppFont.getFont(scale: AppFontTypeScale.buttonDefault , color : Colors.black)),
          // ),
          CustomButton(
            onPressed: (){
              Navigator.of(context).pop();
              _handlePermissionRequest();
            },
            text : loc?.cameraPermissionEnable ?? ""
          ),
          const SizedBox(height : 10),
          CustomButton(
            onPressed: (){
              Navigator.of(context).pop();
              _showPermissionRejectedSheet();
            },
            text : loc?.cancelText ?? "",
            borderColor: AppColors.primaryColor,
            textColor: AppColors.primaryColor,
            buttonType: CustomButtonType.Secondary,
          )
          // ElevatedButton(
          //   onPressed: (){
          //     Navigator.of(context).pop();
          //     _showPermissionRejectedSheet();
          //   },
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: AppColors.gray5.withValues(alpha : 0.16),
          //     foregroundColor: Colors.white,
          //     disabledBackgroundColor: AppColors.gray2,
          //     disabledForegroundColor: AppColors.gray3,
          //     padding: const EdgeInsets.symmetric(vertical: 13),
          //     minimumSize: Size(double.infinity , 0),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(100),
          //     ),
          //     splashFactory: InkRipple.splashFactory,
          //   ),
          //   child: Text(loc?.cancelText ?? "" , style : AppFont.getFont(scale: AppFontTypeScale.buttonDefault , color : Colors.black)),
          // )
        ],
      ),
    );
  }

  Future<void> _handlePermissionRequest() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      if (!mounted) return;
      setState(() {
        _isCameraPermissionGranted = true;
        _changeToCamera = true;
      });
      _initializeCamera();
    } else {
      if (!mounted) return;
      _showPermissionRejectedSheet();
    }
  }

  // Camera utilities
  Future<void> _initializeCamera() async {
    await _disposeCamera();
    final cameras = await availableCameras();
    final backCamera = cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first);

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing camera: $e');
      if(mounted) _showPermissionRejectedSheet();
    }
  }

  void _showPermissionRejectedSheet(){
    final loc = AppLocalizations.of(context);
    //TODO Add Sheet if permissions rejected
    // BottomSheetDialogStatus.show(
    //     context,
    //     icon: getAssets(Assets.icons.icCamera).toSvgPicture(width : 120 , height : 120),
    //     titleText: Text(
    //       loc?.ktpVerifyCameraDeniedTitle ?? "",
    //       textAlign: TextAlign.center,
    //       style: AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //     ),
    //     subtitleText: Text(
    //         loc?.ktpVerifyCameraDeniedDesc ?? "",
    //         textAlign: TextAlign.center,
    //         style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
    //     ),
    //     primaryButton: CustomButton(
    //       onPressed:(){
    //         Navigator.pop(context);
    //       },
    //       text : loc?.ktpVerifyCameraOpenSettings ?? "",
    //     )
    // );
  }

  Future<void> _takeAndCropPicture() async {
    if (!_isCameraInitialized || _cameraController == null || _cameraController!.value.isTakingPicture) {
      return;
    }
    setState(() { _isProcessing = true; });

    try {
      final XFile imageFile = await _cameraController!.takePicture();
      final String originalPath = imageFile.path;
      final imageBytes = await imageFile.readAsBytes();
      final img.Image originalImage = img.decodeImage(imageBytes)!;

      // =======================================================================
      // PENGATURAN UMUM (Sama untuk kedua crop)
      // =======================================================================
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;
      final previewWidth = _cameraController!.value.previewSize!.height;
      final previewHeight = _cameraController!.value.previewSize!.width;
      final imageWidth = originalImage.width;

      final screenAspectRatio = screenWidth / screenHeight;
      final previewAspectRatio = previewWidth / previewHeight;

      double scale;
      if (screenAspectRatio > previewAspectRatio) {
        scale = screenWidth / previewWidth;
      } else {
        scale = screenHeight / previewHeight;
      }
      final scaledPreviewWidth = previewWidth * scale;
      final scaledPreviewHeight = previewHeight * scale;

      final offsetX = (scaledPreviewWidth - screenWidth) / 2.0;
      final offsetY = (scaledPreviewHeight - screenHeight) / 2.0;

      final imageScale = imageWidth / scaledPreviewWidth;

      final Directory tempDir = await getTemporaryDirectory();
      final int timestamp = DateTime.now().millisecondsSinceEpoch;

      // =======================================================================
      // CROP 1: KTP PENUH (Logika Asli Anda)
      // =======================================================================

      // Posisi frame KTP di layar
      final frameXOnScreen = (screenWidth - AppConstants.ktpFrameWidth) / 2.0;
      final frameYOnScreen = (screenHeight - AppConstants.ktpFrameHeight) / 2.0;

      // Terjemahkan ke preview
      final frameXInPreview = frameXOnScreen + offsetX;
      final frameYInPreview = frameYOnScreen + offsetY;

      // Terjemahkan ke gambar asli
      final cropX_ktp = (frameXInPreview * imageScale).round();
      final cropY_ktp = (frameYInPreview * imageScale).round();
      final cropWidth_ktp = (AppConstants.ktpFrameWidth * imageScale).round();
      final cropHeight_ktp = (AppConstants.ktpFrameHeight * imageScale).round();

      // Lakukan crop KTP
      final img.Image croppedKtpImage = img.copyCrop(
        originalImage,
        x: cropX_ktp,
        y: cropY_ktp,
        width: cropWidth_ktp,
        height: cropHeight_ktp,
      );

      // Simpan gambar KTP
      final String croppedKtpFilePath = '${tempDir.path}/cropped_ktp_$timestamp.jpg';
      await File(croppedKtpFilePath).writeAsBytes(img.encodeJpg(croppedKtpImage));

      // =======================================================================
      // CROP 2: TANDA TANGAN (Logika Baru)
      // =======================================================================

      const double dashedBoxWidth = 80.0;
      const double dashedBoxHeight = 104.0;
      const double dashedBoxPaddingRight = 24.0;

      // Posisi relatif di dalam frame KTP
      final dashedBoxX_relative = AppConstants.ktpFrameWidth - dashedBoxPaddingRight - dashedBoxWidth;
      final dashedBoxY_relative = (AppConstants.ktpFrameHeight - dashedBoxHeight) / 2.0;

      // Posisi absolut di layar
      final dashedBoxXOnScreen = frameXOnScreen + dashedBoxX_relative;
      final dashedBoxYOnScreen = frameYOnScreen + dashedBoxY_relative;

      // Terjemahkan ke preview
      final dashedBoxXInPreview = dashedBoxXOnScreen + offsetX;
      final dashedBoxYInPreview = dashedBoxYOnScreen + offsetY;

      // Terjemahkan ke gambar asli
      final cropX_sig = (dashedBoxXInPreview * imageScale).round();
      final cropY_sig = (dashedBoxYInPreview * imageScale).round();
      final cropWidth_sig = (dashedBoxWidth * imageScale).round();
      final cropHeight_sig = (dashedBoxHeight * imageScale).round();

      // Lakukan crop tanda tangan
      final img.Image croppedSignatureImage = img.copyCrop(
        originalImage,
        x: cropX_sig,
        y: cropY_sig,
        width: cropWidth_sig,
        height: cropHeight_sig,
      );

      // Simpan gambar tanda tangan
      final String croppedSignatureFilePath = '${tempDir.path}/cropped_signature_$timestamp.jpg';
      await File(croppedSignatureFilePath).writeAsBytes(img.encodeJpg(croppedSignatureImage));

      // =======================================================================
      // UPDATE STATE dengan DUA path
      // =======================================================================
      if (mounted) {
        setState(() {
          fullImagePath = originalPath;
          croppedKtpImagePath = croppedKtpFilePath;
          croppedSignatureImagePath = croppedSignatureFilePath;
        });
      }

    } catch (e) {
      print("Error taking or cropping picture: $e");
    } finally {
      if (mounted) {
        setState(() { _isProcessing = false; });
      }
    }
  }

  Future<void> _handleTapToFocus(TapUpDetails details) async {
    if (!_isCameraInitialized || _cameraController == null) {
      return;
    }

    final Offset localTapPosition = details.localPosition;

    setState(() {
      _focusPoint = localTapPosition;
    });

    _focusAnimationController.reset();
    _focusAnimationController.forward();

    try {
      final double x = localTapPosition.dx / AppConstants.ktpFrameWidth;
      final double y = localTapPosition.dy / AppConstants.ktpFrameHeight;

      final focusPoint = Offset(x, y);

      await _cameraController!.setFocusPoint(focusPoint);
      await _cameraController!.setFocusMode(FocusMode.auto);
    } catch (e) {
      print("Error setting focus point: $e");
    }
  }

  Widget _buildCameraPreview(){
    if (_isCameraPermissionGranted && croppedKtpImagePath.isEmpty) {
      if (_isCameraInitialized && _cameraController != null) {
        return SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _cameraController!.value.previewSize?.height ?? 1,
              height: _cameraController!.value.previewSize?.width ?? 1,
              child: CameraPreview(_cameraController!),
            ),
          ),
        );
      } else {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }
    } else {
      return Container(
          width : double.infinity,
          height : double.infinity,
          child : Stack(
            children: [
              if(fullImagePath.isNotEmpty)
                Container(
                    width : double.infinity,
                    height : double.infinity,
                    child : Image.file(File(fullImagePath) , fit : BoxFit.cover)
                ),
              Center(
                child : CustomPaint(
                  size: Size(AppConstants.ktpFrameWidth, AppConstants.ktpFrameHeight),
                  painter: KtpFramePainter(),
                ),
              ),
              Center(
                child : Align(
                    alignment: Alignment.centerRight,
                    child : Padding(
                      padding : const EdgeInsets.only(right : 24),
                      child : CustomPaint(
                        size : Size(80 , 104),
                        painter: DashedPainter(
                          color: AppColors.gray3,
                          strokeWidth: 2,
                          dashWidth: 8,
                          dashSpace: 8,
                          radius: 10.0,
                        ),
                      ),
                    )
                ),
              )
            ],
          )
      );
    }
  }

  Widget _buildTheHoleOfCameraPreview(){
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        AppColors.black2.withOpacity(0.6),
        BlendMode.srcOut,
      ),
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.black,
              backgroundBlendMode: BlendMode.dstOut,
            ),
          ),
          Center(
            child: Container(
              width: 343,
              height: 221,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraUtilities(BuildContext context){
    final loc = AppLocalizations.of(context);
    return SafeArea(
      child: Stack(
        children: [
          if(croppedKtpImagePath.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
              child: Text(
                loc?.ktpVerifyScanTitle ?? "",
                style: AppFont.getFont(
                  scale: AppFontTypeScale.titleLarge,
                  color: Colors.white,
                ),
              ),
            ),
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: croppedKtpImagePath.isEmpty ? ShutterButton(onPressed: _takeAndCropPicture)
                  :
              Padding(
                  padding : const EdgeInsets.symmetric(horizontal: 20),
                  child : _buildRetakeSubmit(
                      retake : () {
                        setState(() {
                          croppedKtpImagePath = "";
                        });
                        _initializeCamera();
                      },
                      submit : () async {
                        //TODO Move to the new screen
                        String base64Image = await imageFileToBase64(croppedKtpImagePath);
                        String base64WithPrefix = 'data:image/jpeg;base64,$base64Image';
                        //TODO Submit KTP as base64
                        //context.read<KycBloc>().add(KycKtpSubmitImageEvent(base64Image: base64WithPrefix));
                        context.pushNamed("faceLiveness");
                      }
                  )
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<String> imageFileToBase64(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    return base64Encode(bytes);
  }

  Widget _buildRetakeSubmit({VoidCallback? retake, VoidCallback? submit}){
    final loc = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
            child : CustomButton(
              onPressed: (){
                retake?.call();
              },
              text : loc?.retakeText ?? "",
              borderColor: AppColors.primaryColor,
              textColor: AppColors.primaryColor,
              buttonType: CustomButtonType.Secondary,
            )
        ),
        const SizedBox(width : 8),
        Expanded(
            child : CustomButton(
              onPressed: (){
                submit?.call();
              },
              text : loc?.submitText ?? "",
            )
        )
      ],
    );
  }

  Widget _buildHandleTapToFocusAndKtpFrame(){
    return Center(
      child: SizedBox(
        width: AppConstants.ktpFrameWidth,
        height: AppConstants.ktpFrameHeight,
        child: GestureDetector(
          onTapUp: _handleTapToFocus,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(AppConstants.ktpFrameWidth, AppConstants.ktpFrameHeight),
                painter: KtpFramePainter(),
              ),
              Align(
                  alignment: Alignment.centerRight,
                  child : Padding(
                    padding : const EdgeInsets.only(right : 24),
                    child : CustomPaint(
                      size : Size(80 , 104),
                      painter: DashedPainter(
                        color: Colors.white,
                        strokeWidth: 2,
                        dashWidth: 8,
                        dashSpace: 8,
                        radius: 10.0,
                      ),
                    ),
                  )
              ),
              if (_focusPoint != null)
                Positioned(
                  left: _focusPoint!.dx - 30,
                  top: _focusPoint!.dy - 30,
                  child: FadeTransition(
                    opacity: _focusAnimation,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _disposeCamera() async {
    try {
      await _cameraController?.dispose();
      _cameraController = null;
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
        });
      }
    } catch (e) {
      print("Error disposing camera: $e");
    }
  }

  Widget _buildIntroductionVerify(){
    final loc = AppLocalizations.of(context);
    return BasePage(
      hideAppBar: true,
      safeTop : true,
      safeBottom: true,
      child : Container(
        padding : const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
        child : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc?.ktpVerifyScreenTitle ?? "",
              style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
            ),
            Expanded(
              child : Center(
                child : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    getAssets(Assets.icons.identityCard).toSvgPicture(width : 120 , height : 120),
                    Text(
                      loc?.ktpVerifyTitle ?? "",
                      style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                    ),
                    const SizedBox(height : 8),
                    Text(
                      loc?.ktpVerifyDesc ?? "",
                      style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
                    )
                  ],
                )
              )
            ),
            Row(
              children: [
                Expanded(
                  child : CustomButton(
                    onPressed: (){
                      context.pushNamed("faceLiveness");
                    },
                    text : loc?.ktpVerifySkip ?? "",
                    buttonType: CustomButtonType.Secondary,
                    textColor: AppColors.primaryColor,
                    borderColor: AppColors.primaryColor,
                  )
                ),
                const SizedBox(width : 8),
                Expanded(
                  child : CustomButton(
                    onPressed: (){
                      _checkAndRequestCameraPermission();
                    },
                    text : loc?.ktpVerifyNow ?? ""
                  )
                ),
              ],
            )
          ],
        )
      )
    );
  }

  Widget _buildVerifyIdentity(){
    final loc = AppLocalizations.of(context);
    return BasePage(
      extendBodyBehindAppBar: true,
      safeTop: false,
      systemUiOverlayStyle: SystemUiOverlayStyle.dark,
      backButtonColor: Colors.white,
      onLeftClick: (){
        //TODO
      },
      onBackPressed: () async {
        //TODO
        return true;
      },
      child: Stack(
        children: [
          _buildCameraPreview(),
          _buildTheHoleOfCameraPreview(),
          if(croppedKtpImagePath.isEmpty)
            _buildHandleTapToFocusAndKtpFrame(),
          _buildCameraUtilities(context),
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
    // return BlocProvider.value(
    //     value : _kycBloc,
    //     child : BlocListener<KycBloc , KycState>(
    //         listener : (context , state) async {
    //           if(state.ktpProcessing?.status == ProcessingStatus.processing){
    //             BottomSheetDialogStatus.show(
    //               context,
    //               icon : getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
    //               titleText: Text(
    //                   loc?.ktpVerifyScanLoadingTitle ?? "",
    //                   textAlign: TextAlign.center,
    //                   style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
    //               ),
    //               subtitleText: Text(
    //                   loc?.ktpVerifyScanLoadingDesc ?? "",
    //                   textAlign: TextAlign.center,
    //                   style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
    //               ),
    //             );
    //           } else if(state.ktpProcessing?.status == ProcessingStatus.success){
    //             if(state.ktpDataProcessing?.status == ProcessingStatus.success){
    //               if(state.kycWorkflowStatus == KycWorkflowStatus.ktpSubmitted){
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 await _disposeCamera();
    //                 var ktpData = state.ktpData;
    //                 ktpData?.croppedImagePath = croppedImagePath;
    //                 await SharedPreferences.getInstance().then((prefs){
    //                   prefs.setString(AppConstants.SUBMITTED_KTP_IMAGE , croppedImagePath);
    //                 });
    //                 context.pushNamed('ktpReview' , extra : ktpData);
    //               }
    //             } else if(state.ktpDataProcessing?.status == ProcessingStatus.failure){
    //               if(state.error_code == 2305){
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 _showVerificationCouldNotContinue(loc);
    //               } else if(state.error_code == 2301 || state.error_code == 2302 || state.error_code == 2303 || state.error_code == 2316){
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 BottomSheetDialogStatus.show(
    //                     context,
    //                     icon : getAssets(Assets.icons.icKtpFind).toSvgPicture(width: 120 , height: 120),
    //                     titleText : Text(
    //                       loc?.ktpVerifyFailedTitle ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     subtitleText: Text(
    //                       loc?.ktpVerifyFailedDesc ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     primaryButton: CustomButton(
    //                         onPressed: (){
    //                           Navigator.pop(context);
    //                           setState(() {
    //                             croppedImagePath = "";
    //                           });
    //                           _initializeCamera();
    //                         },
    //                         text : loc?.retakeKtp ?? ""
    //                     )
    //                 );
    //               } else if(state.error_code == 2304){
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 BottomSheetDialogStatus.show(
    //                     context,
    //                     icon : getAssets(Assets.icons.icKtpFind).toSvgPicture(width: 120 , height: 120),
    //                     titleText : Text(
    //                       loc?.ktpVerifyFailedUsedTitle ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     subtitleText: Text(
    //                       loc?.ktpVerifyFailedUsedDesc ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     primaryButton: CustomButton(
    //                         onPressed: (){
    //                           Navigator.pop(context);
    //                           setState(() {
    //                             croppedImagePath = "";
    //                           });
    //                           _initializeCamera();
    //                         },
    //                         text : loc?.retakeKtp ?? ""
    //                     ),
    //                     secondaryButton: CustomButton(
    //                         onPressed: (){
    //                           //TODO Open customer service
    //                           Navigator.pop(context);
    //                         },
    //                         buttonType: CustomButtonType.Secondary,
    //                         borderColor: AppColors.black1,
    //                         textColor: AppColors.black1,
    //                         text : loc?.contactCustomerService ?? ""
    //                     )
    //                 );
    //               } else if(state.error_code == 2313){
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 BottomSheetDialogStatus.show(
    //                     context,
    //                     icon : getAssets(Assets.icons.icKtpFind).toSvgPicture(width : 120 , height : 120),
    //                     titleText : Text(
    //                       loc?.ktpVerifySubmittedTitle ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     subtitleText: Text(
    //                       loc?.ktpVerifySubmittedDesc ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     primaryButton: CustomButton(
    //                       onPressed: (){
    //                         Navigator.pop(context);
    //                       },
    //                       text : loc?.contactCustomerService ?? "",
    //                     )
    //                 );
    //               } else {
    //                 BottomSheetDialogStatus.dismiss(context);
    //                 BottomSheetDialogStatus.show(
    //                     context,
    //                     icon : getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
    //                     titleText : Text(
    //                       loc?.ktpVerifyCrashTitle ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     subtitleText: Text(
    //                       loc?.ktpVerifyCrashDesc ?? "",
    //                       style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
    //                       textAlign: TextAlign.center,
    //                     ),
    //                     primaryButton: CustomButton(
    //                       onPressed: () async {
    //                         Navigator.pop(context);
    //                         String base64Image = await imageFileToBase64(croppedImagePath);
    //                         String base64WithPrefix = 'data:image/jpeg;base64,$base64Image';
    //                         context.read<KycBloc>().add(KycKtpSubmitImageEvent(base64Image: base64WithPrefix));
    //                       },
    //                       text: loc?.tryAgain ?? "",
    //                     )
    //                 );
    //               }
    //             }
    //           } else if(state.ktpProcessing?.status == ProcessingStatus.failure){
    //             BottomSheetDialogStatus.dismiss(context);
    //             _showVerificationCouldNotContinue(loc);
    //           }
    //         },
    //         child : BlocBuilder<KycBloc , KycState>(
    //             builder : (context , state){
    //               return BasePage(
    //                 extendBodyBehindAppBar: true,
    //                 safeTop: false,
    //                 systemUiOverlayStyle: SystemUiOverlayStyle.dark,
    //                 backButtonColor: Colors.white,
    //                 onLeftClick: (){
    //                   //TODO
    //                 },
    //                 onBackPressed: () async {
    //                   //TODO
    //                   return true;
    //                 },
    //                 child: Stack(
    //                   children: [
    //                     _buildCameraPreview(),
    //                     _buildTheHoleOfCameraPreview(),
    //                     if(croppedImagePath.isEmpty)
    //                       _buildHandleTapToFocusAndKtpFrame(),
    //                     _buildCameraUtilities(context),
    //                     if (_isProcessing)
    //                       Container(
    //                         color: Colors.black.withOpacity(0.5),
    //                         child: const Center(child: CircularProgressIndicator(color: Colors.white)),
    //                       ),
    //                   ],
    //                 ),
    //               );
    //             }
    //         )
    //     )
    // );
  }

  @override
  Widget build(BuildContext context) {
    return _changeToCamera ? _buildVerifyIdentity() : _buildIntroductionVerify();
  }
  void _showVerificationCouldNotContinue(AppLocalizations? loc){
    // BottomSheetDialogStatus.show(
    //     context,
    //     icon : getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
    //     titleText : Text(
    //       loc?.ktpVerifyRejectedTitle ?? "",
    //       style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
    //       textAlign: TextAlign.center,
    //     ),
    //     subtitleText: Text(
    //       loc?.ktpVerifyRejectedDesc ?? "",
    //       style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
    //       textAlign: TextAlign.center,
    //     ),
    //     primaryButton: CustomButton(
    //       onPressed: (){
    //         Navigator.pop(context);
    //       },
    //       text: loc?.contactCustomerService ?? "",
    //     )
    // );
    //TODO Uncomment
  }
}