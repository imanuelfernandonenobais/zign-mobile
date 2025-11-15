import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/features/kyc/bloc/kyc_bloc.dart';
import 'package:zign/features/kyc/bloc/kyc_event.dart';
import 'package:zign/features/kyc/bloc/kyc_state.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class FaceLivenessPage extends StatefulWidget {
  const FaceLivenessPage({super.key});

  @override
  _FaceLivenessPageState createState() => _FaceLivenessPageState();
}

class _FaceLivenessPageState extends State<FaceLivenessPage> with WidgetsBindingObserver , TickerProviderStateMixin {
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
        enableContours: true,
        enableClassification: true,
        minFaceSize: 0.3,
        performanceMode: FaceDetectorMode.fast),
  );

  late CameraController cameraController;
  bool isCameraInitialized = false;
  String? resultImagePath = null;
  bool isDetecting = false;
  bool isFrontCamera = true;
  List<String> challengeActions = ['smile', 'blink', 'lookRight', 'lookLeft' , 'neutral position'];
  int currentActionIndex = 0;
  bool waitingForNeutral = false;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  bool _changeToCamera = false;
  bool _isCameraPermissionGranted = false;

  double? smilingProbability;
  double? leftEyeOpenProbability;
  double? rightEyeOpenProbability;
  double? headEulerAngleY;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 1. Pisahkan 'neutral position' dari list utama
    challengeActions = ['smile', 'blink', 'lookRight', 'lookLeft'];

    // 2. Acak aksi-aksi tersebut
    challengeActions.shuffle();

    // 3. Tambahkan 'neutral position' sebagai langkah TERAKHIR
    challengeActions.add('neutral position');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
  }

  // Initialize the camera controller
  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.front);
    cameraController = CameraController(frontCamera, ResolutionPreset.high,
        enableAudio: false);
    await cameraController.initialize();
    if (mounted) {
      setState(() {
        isCameraInitialized = true;
      });
      startFaceDetection();
    }
  }

  // Start face detection on the camera image stream
  void startFaceDetection() {
    if (isCameraInitialized) {
      cameraController.startImageStream((CameraImage image) {
        if (!isDetecting) {
          isDetecting = true;
          detectFaces(image).then((_) {
            isDetecting = false;
          });
        }
      });
    }
  }

  // Detect faces in the camera image
  Future<void> detectFaces(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation270deg,
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (!mounted) return;

      if (faces.isNotEmpty) {
        final face = faces.first;
        setState(() {
          smilingProbability = face.smilingProbability;
          leftEyeOpenProbability = face.leftEyeOpenProbability;
          rightEyeOpenProbability = face.rightEyeOpenProbability;
          headEulerAngleY = face.headEulerAngleY;
        });
        checkChallenge(face);
      }
    } catch (e) {
      debugPrint('Error in face detection: $e');
    }
  }

  // Check if the face is performing the current challenge action
  void checkChallenge(Face face) async {
    if (waitingForNeutral) {
      if (isNeutralPosition(face)) {
        waitingForNeutral = false;
      } else {
        return;
      }
    }

    String currentAction = challengeActions[currentActionIndex];
    bool actionCompleted = false;

    switch (currentAction) {
      case 'smile':
        actionCompleted =
            face.smilingProbability != null && face.smilingProbability! > 0.5;
        break;
      case 'blink':
        actionCompleted = (face.leftEyeOpenProbability != null &&
            face.leftEyeOpenProbability! < 0.3) ||
            (face.rightEyeOpenProbability != null &&
                face.rightEyeOpenProbability! < 0.3);
        break;
      case 'lookRight':
        actionCompleted =
            face.headEulerAngleY != null && face.headEulerAngleY! < -10;
        break;
      case 'lookLeft':
        actionCompleted =
            face.headEulerAngleY != null && face.headEulerAngleY! > 10;
        break;
      case 'neutral position':
        actionCompleted = isNeutralPosition(face);
        break;
    }

    if (actionCompleted) {
      currentActionIndex++;
      if (currentActionIndex >= challengeActions.length) {
        currentActionIndex = 0;
        final XFile file = await cameraController.takePicture();
        setState(() {
          resultImagePath = file.path;
        });
        // if (mounted) {
        //   Navigator.pop(context, true);
        // }
      } else {
        waitingForNeutral = true;
      }
    }
  }

  // Check if the face is in a neutral position
  bool isNeutralPosition(Face face) {
    return (face.smilingProbability == null ||
        face.smilingProbability! < 0.1) &&
        (face.leftEyeOpenProbability == null ||
            face.leftEyeOpenProbability! > 0.7) &&
        (face.rightEyeOpenProbability == null ||
            face.rightEyeOpenProbability! > 0.7) &&
        (face.headEulerAngleY == null ||
            (face.headEulerAngleY! > -10 && face.headEulerAngleY! < 10));
  }

  @override
  void dispose() {
    cameraController.stopImageStream();
    faceDetector.close();
    cameraController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _buildFaceLivenessArea(BuildContext context){
    if(resultImagePath != null){
      final loc = AppLocalizations.of(context);

      return Column(
        children: [
          Expanded(
            child : Center(
              child : Container(
                width: 300,
                height: 300,
                child: ClipOval(
                  child: Image.file(
                    File(resultImagePath!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )
          ),
          Padding(
              padding : const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Tambah padding vertikal
              child : Row(
                children: [
                  Expanded(
                      child : CustomButton(
                        onPressed: (){
                          setState(() {
                            resultImagePath = null;
                          });
                        },
                        borderColor: AppColors.primaryColor,
                        textColor: AppColors.primaryColor,
                        text : loc?.retakeText ?? "",
                        buttonType: CustomButtonType.Secondary,
                      )
                  ),
                  const SizedBox(width : 8),
                  Expanded(
                      child : CustomButton(
                          onPressed: (){
                            context.read<KycBloc>().add(KycFaceVerifyEvent(croppedFaceImage: resultImagePath ?? ""));
                          },
                          text : loc?.submitText ?? ""
                      )
                  )
                ],
              )
          )
        ],
      );
    }
    return isCameraInitialized
        ? Stack(
      children: [
        Positioned.fill(
          child: CameraPreview(cameraController),
        ),
        CustomPaint(
          painter: HeadMaskPainter(),
          child: Container(),
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black54,
            child: Column(
              children: [
                Text(
                  getActionDescription(challengeActions[currentActionIndex]),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Step ${currentActionIndex + 1} of ${challengeActions.length}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black54,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smile: ${smilingProbability != null ? (smilingProbability! * 100).toStringAsFixed(2) : 'N/A'}%',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Blink: ${leftEyeOpenProbability != null && rightEyeOpenProbability != null ? (((leftEyeOpenProbability! + rightEyeOpenProbability!) / 2) * 100).toStringAsFixed(2) : 'N/A'}%',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Look: ${headEulerAngleY != null ? headEulerAngleY!.toStringAsFixed(2) : 'N/A'}°',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    )
        : const Center(child: CircularProgressIndicator());
  }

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
        initializeCamera();
      } else {
        initializeCamera();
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

  void _showPermissionRejectedSheet(){
    final loc = AppLocalizations.of(context);
    BottomSheetDialogStatus.show(
        context,
        icon: getAssets(Assets.icons.icCamera).toSvgPicture(width : 120 , height : 120),
        titleText: Text(
          loc?.cameraDeniedTitle ?? "",
          textAlign: TextAlign.center,
          style: AppFont.getFont(scale: AppFontTypeScale.titleLarge),
        ),
        subtitleText: Text(
            loc?.cameraDeniedDesc ?? "",
            textAlign: TextAlign.center,
            style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
        ),
        primaryButton: CustomButton(
          onPressed:() async {
            await openAppSettings();
          },
          text : loc?.openSettings ?? "",
        )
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
        ],
      ),
    );
  }

  Future<void> _handlePermissionRequest() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      if (!mounted) return;
      setState(() {
        _changeToCamera = true;
      });
      initializeCamera();
    } else {
      if (!mounted) return;
      _showPermissionRejectedSheet();
    }
  }

  Widget _buildFaceIntroduction(){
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
                    loc?.faceVerifyScreenTitle ?? "",
                    style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                ),
                Expanded(
                    child : Center(
                        child : Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            getAssets(Assets.icons.userVerification).toSvgPicture(width : 120 , height : 120),
                            Text(
                                loc?.faceVerifyTitle ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                            ),
                            const SizedBox(height : 8),
                            Text(
                                loc?.faceVerifyDesc ?? "",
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
                            context.pushNamed("mainScreen");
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

  void _backLogic(){
    if(resultImagePath?.isNotEmpty == true){
      setState(() {
        resultImagePath = null;
      });
    } else if(_changeToCamera){
      setState(() {
        _changeToCamera = false;
      });
    }
  }

  Widget _buildFaceLiveness(BuildContext context){
    return BasePage(
        hideAppBar: false,
        safeTop: true,
        safeBottom: true,
        title: 'Verify your identity',
        onLeftClick: (){
          _backLogic();
        },
        onBackPressed: () async {
          _backLogic();
          return false;
        },
        child : _buildFaceLivenessArea(context)
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create : (context) => getIt<KycBloc>(),
      child : BlocListener<KycBloc , KycState>(
        listener : (context , state) async {
          if(state.loading.status == ProcessingStatus.processing){
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.faceLoadingTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.faceLoadingDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              ),
            );
          } else if(state.loading.status == ProcessingStatus.success){
            BottomSheetDialogStatus.dismiss(context);
            await Future.delayed(const Duration(milliseconds: 300));
            context.goNamed("mainScreen" , extra : true);
          } else if(state.loading.status == ProcessingStatus.failure){
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon : getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.faceFailedTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.faceFailedDesc ?? "",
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
        child : BlocBuilder<KycBloc , KycState>(
          builder : (context , state){
            return _changeToCamera ? _buildFaceLiveness(context) : _buildFaceIntroduction();
          }
        )
      )
    );
  }

  // Get the description of the current challenge action
  String getActionDescription(String action) {
    final loc = AppLocalizations.of(context);
    switch (action) {
      case 'smile':
        return loc?.faceSmile ?? "";
      case 'blink':
        return loc?.faceBlink ?? "";
      case 'lookRight':
        return loc?.faceLookRight ?? "";
      case 'lookLeft':
        return loc?.faceLookLeft ?? "";
      case 'neutral position':
        return loc?.faceHoldStill ?? "";
      default:
        return '';
    }
  }
}

// Custom painter for head mask
class HeadMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}