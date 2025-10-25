import 'dart:ui';

abstract class LocaleEvent {}

class ChangeLanguageEvent extends LocaleEvent {
  final Locale locale;
  ChangeLanguageEvent(this.locale);
}
