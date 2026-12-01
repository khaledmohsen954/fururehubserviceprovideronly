import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/error/failure.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/status_state.dart';

part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(const LanguageState());
  Future<void> change(
    Locale locale,
    Future<void> Function(Locale) save, {
    required VoidCallback onSuccess,
  }) async {
    if (isClosed || state.setting.isLoading) return;
    emit(state.copyWith(setting: const StatusState.loading()));
    try {
      await save(locale);
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            setting: const StatusState.failure(
              Failure(AppLocaleKey.requestFailed),
            ),
          ),
        );
      }
      return;
    }
    if (isClosed) return;
    emit(state.copyWith(setting: StatusState.success(locale)));
    onSuccess();
  }
}
