import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zign/core/base/base_event.dart';
import 'package:zign/core/base/base_state.dart';

abstract class BaseBloc<Event extends BaseEvent, State extends BaseBlocState>
    extends Bloc<Event, State> {
  BaseBloc(super.state) {
    bindEvent();
  }

  @protected
  void bindEvent();
}
