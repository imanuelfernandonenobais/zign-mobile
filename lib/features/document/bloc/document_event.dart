import 'package:zign/core/base/base_event.dart';

class DocumentEvent extends BaseEvent {}

class UploadDocumentEvent extends DocumentEvent {
  final String filePath;
  UploadDocumentEvent({required this.filePath});
}

class SignDocumentEvent extends DocumentEvent {
  final String documentId;
  final String signId;
  final double coordinateX;
  final double coordinateY;
  final double signWidth;
  final double signHeight;
  final int page;
  SignDocumentEvent({required this.documentId, required this.signId,
    required this.coordinateX , required this.coordinateY ,
    required this.signWidth , required this.signHeight , required this.page});
}