import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

abstract class LoadingAndRefreshState extends LoadingState {
  ProcessingState? get refreshState;
}
