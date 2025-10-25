import 'package:equatable/equatable.dart';
import 'package:zign/core/base/base_state.dart';

enum ProcessingStatus { idle , processing, success, failure }

class ProcessingErrorInfo extends Equatable {
  final String? code;
  final String? message;

  const ProcessingErrorInfo({required this.code, required this.message});

  @override
  List<Object?> get props => [code, message];
}

class ProcessingState extends BaseBlocState {
  final ProcessingStatus status;
  final ProcessingErrorInfo? error;

  ProcessingState({required this.status, this.error});

  @override
  List<Object?> get props => [status, error];
}

class ProcessingCompleteState<T> extends ProcessingState {
  final T data;
  ProcessingCompleteState(this.data) : super(status: ProcessingStatus.success);
}

class ProcessingErrorState extends ProcessingState {
  ProcessingErrorState({String? code, String? message})
      : super(
    status: ProcessingStatus.failure,
    error: ProcessingErrorInfo(code: code ?? "", message: message ?? ""),
  );
}
