import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';


typedef WidgetBuilder<State> = Widget Function(BuildContext, State);

class BlocLoadingWidget<Bloc extends StateStreamable<State>,
State extends LoadingState> extends StatelessWidget {
  final WidgetBuilder<State> child;
  final WidgetBuilder<ProcessingState> onError;
  final Widget loading;

  const BlocLoadingWidget(
      {super.key, required this.loading, required this.onError, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<Bloc, State>(
      builder: (BuildContext context, State state) {
        var loadingState = state.loading;
        if (loadingState.status == ProcessingStatus.processing) {
          return loading;
        }
        if (loadingState.status == ProcessingStatus.failure) {
          return onError.call(context, loadingState);
        }
        return child.call(context, state);
      },
    );
  }
}
