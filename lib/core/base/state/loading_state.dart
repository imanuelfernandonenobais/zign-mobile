import 'package:zign/core/base/base_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

abstract class LoadingState extends BaseBlocState {
  ProcessingState get loading;
}
