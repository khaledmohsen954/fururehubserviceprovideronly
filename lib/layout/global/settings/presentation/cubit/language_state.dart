part of 'language_cubit.dart';

class LanguageState extends Equatable {
  const LanguageState({this.setting = const StatusState.initial()});
  final StatusState<Locale> setting;
  LanguageState copyWith({StatusState<Locale>? setting}) =>
      LanguageState(setting: setting ?? this.setting);

  @override
  List<Object?> get props => [setting];
}
