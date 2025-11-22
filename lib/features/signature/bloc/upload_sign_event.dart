import 'package:zign/core/base/base_event.dart';

class UploadSignEvent extends BaseEvent {}

class UploadSignatureEvent extends UploadSignEvent {
  final String filePath;
  UploadSignatureEvent({required this.filePath});
}
