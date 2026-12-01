import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../locale/app_locale_key.dart';
import '../network/status_state.dart';
import '../theme/app_text_style.dart';
import 'custom_loading.dart';

class NoDataWidget extends StatelessWidget {
  const NoDataWidget({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext c) => Center(
    child: Text(
      message ?? AppLocaleKey.empty.tr(),
      style: AppTextStyle.textG14R(c),
      textAlign: TextAlign.center,
    ),
  );
}

class ExceptionWidget extends StatelessWidget {
  const ExceptionWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext c) => Center(
    child: Padding(
      padding: EdgeInsetsDirectional.all(16.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: AppTextStyle.textG14R(c),
            textAlign: TextAlign.center,
          ),
          Gap(8.h),
          TextButton(onPressed: onRetry, child: Text(AppLocaleKey.retry.tr())),
        ],
      ),
    ),
  );
}

class OfflineWidget extends StatelessWidget {
  const OfflineWidget({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) =>
      ExceptionWidget(message: AppLocaleKey.offline.tr(), onRetry: onRetry);
}

class ApiResponseWidget<T> extends StatelessWidget {
  const ApiResponseWidget({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
    this.isEmpty,
  });
  final StatusState<T> state;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;

  @override
  Widget build(BuildContext c) {
    switch (state.status) {
      case RequestStatus.initial:
      case RequestStatus.loading:
        return const Center(child: CustomLoading());
      case RequestStatus.failure:
        final failure = state.error!;
        if (!failure.serverText && failure.errMessage == AppLocaleKey.offline) {
          return OfflineWidget(onRetry: onRetry);
        }
        return ExceptionWidget(
          message: failure.serverText
              ? failure.errMessage
              : failure.errMessage.tr(),
          onRetry: onRetry,
        );
      case RequestStatus.success:
        final value = state.data;
        if (value == null || (isEmpty?.call(value) ?? false)) {
          return const NoDataWidget();
        }
        return builder(value);
    }
  }
}
