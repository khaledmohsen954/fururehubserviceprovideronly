part of 'home_cubit.dart';

class HomeState extends Equatable {
  const HomeState({
    this.branches = const StatusState.initial(),
    this.orders = const StatusState.initial(),
    this.branch,
  });
  final StatusState<List<BranchModel>> branches;
  final StatusState<OrderPage> orders;
  final BranchModel? branch;
  HomeState copyWith({
    StatusState<List<BranchModel>>? branches,
    StatusState<OrderPage>? orders,
    BranchModel? branch,
    bool clearBranch = false,
  }) => HomeState(
    branches: branches ?? this.branches,
    orders: orders ?? this.orders,
    branch: clearBranch ? null : branch ?? this.branch,
  );
  @override
  List<Object?> get props => [branches, orders, branch];
}
