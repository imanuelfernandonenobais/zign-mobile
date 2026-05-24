import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/kyc/kyc_repository.dart';
import 'package:zign/features/kyc/bloc/kyc_event.dart';
import 'package:zign/features/kyc/bloc/kyc_state.dart';
import 'package:path/path.dart' as p;

@injectable
class KycBloc extends BaseBloc<KycEvent, KycState> {
  late final ApiService _apiService;
  late final KycRepository _repository;

  KycBloc(this._apiService, this._repository)
      : super(KycState(loading: ProcessingState(status: ProcessingStatus.processing)));

  @override
  void bindEvent() {
    on<KycKtpVerifyEvent>(_onKycKtpVerifyEvent);
    on<KycFaceVerifyEvent>(_onKycFaceVerifyEvent);
  }
  FutureOr<void> _onKycKtpVerifyEvent(KycKtpVerifyEvent event , Emitter<KycState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final cardFile = await MultipartFile.fromFile(
      event.croppedKtpImage,
      filename: p.basename(event.croppedKtpImage), // -> "card_identity"
      contentType: MediaType('image', 'jpeg'),
    );

    final faceFile = await MultipartFile.fromFile(
      event.croppedFaceImage,
      filename: p.basename(event.croppedFaceImage), // -> "face_identity"
      contentType: MediaType('image', 'jpeg'),
    );
    List<MultipartFile> fileList = [
      cardFile,
      faceFile,
    ];
    FormData formData = FormData.fromMap({
      'files': fileList,
    });
    final response = await _repository.verifyKtp(
      data : formData
    );
    if(response.success == true){
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success)
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure)
      ));
    }
  }
  FutureOr<void> _onKycFaceVerifyEvent(KycFaceVerifyEvent event, Emitter<KycState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing),
    ));

    // --- Ambil koordinat lokasi ---
    double? latitude;
    double? longitude;
    final position = await _getLocationOrNull();
    if (position != null) {
      latitude = position.latitude;   // double
      longitude = position.longitude; // double
    }

    // Kompres gambar sebelum upload
    final compressedPath = await FlutterImageCompress.compressAndGetFile(
      event.croppedFaceImage,
      p.join(p.dirname(event.croppedFaceImage), 'face_identity.jpg'),
      quality: 50,
      format: CompressFormat.jpeg,
    );
    final fileToUpload = compressedPath != null ? compressedPath.path : event.croppedFaceImage;

    final faceFile = await MultipartFile.fromFile(
      fileToUpload,
      filename: 'face_identity.jpg',
      contentType: MediaType('image', 'jpeg'),
    );

    List<MultipartFile> fileList = [
      faceFile,
    ];

    final formData = FormData.fromMap({
      "files" : fileList,
      if (latitude != null) "latitude": latitude.toString(),
      if (longitude != null) "longitude": longitude.toString(),
    });

    final response = await _repository.verifyFace(data: formData);
    if (response.success == true) {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success),
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure),
      ));
    }
  }
  Future<Position?> _getLocationOrNull() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }
}