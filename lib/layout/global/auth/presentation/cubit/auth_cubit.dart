import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:futurehube/core/network/status_state.dart';

import '../../data/model/auth_model.dart';
import '../../data/repo/auth_repo.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.repo) : super(const AuthState());
  final AuthRepo repo;
  Future<void> restore({required void Function(bool) onReady}) async {
    if (isClosed || state.session.isLoading) return;
    emit(state.copyWith(session: const StatusState.loading()));
    final result = await repo.restore();
    if (isClosed) return;
    result.fold((f) => emit(state.copyWith(session: StatusState.failure(f))), (
      p,
    ) {
      emit(state.copyWith(session: StatusState.success(p)));
      onReady(p != null);
    });
  }

  Future<void> login(
    String mobile,
    String password, {
    String? puncherId,
    required void Function() onReady,
  }) async {
    if (isClosed || state.login.isLoading) return;
    emit(state.copyWith(login: const StatusState.loading()));
    final result = await repo.login(mobile, password, puncherId: puncherId);
    if (isClosed) return;
    await result.fold(
      (f) async => emit(state.copyWith(login: StatusState.failure(f))),
      (reply) async {
        if (reply.token == null) {
          emit(
            state.copyWith(
              login: const StatusState.success(false),
              accounts: reply.accounts,
            ),
          );
          return;
        }
        // Profile retry resumes using the saved token instead of submitting credentials twice.
        await loadAfterLogin(onReady);
      },
    );
  }

  Future<void> loadAfterLogin(void Function() onReady) async {
    if (isClosed || state.session.isLoading) return;
    emit(
      state.copyWith(
        login: const StatusState.loading(),
        session: const StatusState.loading(),
        accounts: [],
      ),
    );
    final result = await repo.profile();
    if (isClosed) return;
    result.fold(
      (f) => emit(
        state.copyWith(
          login: const StatusState.initial(),
          session: StatusState.failure(f),
        ),
      ),
      (p) {
        emit(
          state.copyWith(
            login: const StatusState.success(true),
            session: StatusState.success(p),
          ),
        );
        onReady();
      },
    );
  }

  Future<void> logout(void Function() onSignedOut) async {
    if (isClosed || state.exiting.isLoading) return;
    emit(state.copyWith(exiting: const StatusState.loading()));
    final result = await repo.logout();
    if (isClosed) return;
    result.fold((f) => emit(state.copyWith(exiting: StatusState.failure(f))), (
      _,
    ) {
      emit(state.copyWith(exiting: const StatusState.success(true)));
      onSignedOut();
    });
  }
}
