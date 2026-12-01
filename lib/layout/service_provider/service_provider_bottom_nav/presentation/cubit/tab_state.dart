part of 'tab_cubit.dart';

class TabState extends Equatable {
  const TabState(this.index, this.visited);
  final int index;
  final Set<int> visited;
  @override
  List<Object?> get props => [index, visited];
}
