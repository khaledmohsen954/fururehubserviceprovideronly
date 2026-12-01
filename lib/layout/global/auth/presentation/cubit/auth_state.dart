part of 'auth_cubit.dart';

class AuthState extends Equatable {
  const AuthState({
    this.session = const StatusState.initial(),
    this.login = const StatusState.initial(),
    this.exiting = const StatusState.initial(),
    this.accounts = const [],
  });
  final StatusState<ProviderProfile?> session;
  final StatusState<bool> login, exiting;
  final List<AccountChoice> accounts;
  AuthState copyWith({
    StatusState<ProviderProfile?>? session,
    StatusState<bool>? login,
    StatusState<bool>? exiting,
    List<AccountChoice>? accounts,
  }) => AuthState(
    session: session ?? this.session,
    login: login ?? this.login,
    exiting: exiting ?? this.exiting,
    accounts: accounts ?? this.accounts,
  );

  @override
  List<Object?> get props => [session, login, exiting, accounts];
}
