import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'language_event.dart';
import 'language_state.dart';

class LanguageBloc extends Bloc<LocaleEvent, LanguageState>  {
  LanguageBloc()
      : super(LanguageState(locale: PlatformDispatcher.instance.locale)){
    on<ChangeLanguageEvent>((event , emit){
      emit(LanguageState(locale: event.locale));
    });
  }
}
