import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'tab_state.dart';

class TabCubit extends Cubit<TabState> {
  TabCubit() : super(const TabState(0, {0}));
  void select(int index) {
    if (index < 0 || index > 3 || state.index == index) return;
    emit(TabState(index, {...state.visited, index}));
  }
}
