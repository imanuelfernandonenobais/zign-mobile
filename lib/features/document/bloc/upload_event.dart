import 'package:zign/core/base/base_event.dart';

class UploadEvent extends BaseEvent {}

class UploadDocumentEvent extends UploadEvent {
  final String filePath;
  UploadDocumentEvent({required this.filePath});
}
