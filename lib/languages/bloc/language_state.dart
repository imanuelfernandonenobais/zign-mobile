import 'dart:ui';
import 'package:equatable/equatable.dart';

class LanguageState extends Equatable {
  final Locale locale;
  LanguageState({required this.locale});

  LanguageState copyWith({
    Locale? locale
  }) {
    return LanguageState(
      locale : locale ?? this.locale
    );
  }

  @override
  List<Object?> get props => [locale];
}
