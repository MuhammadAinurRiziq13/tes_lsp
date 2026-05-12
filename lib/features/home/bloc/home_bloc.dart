import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/repository/auth_repository.dart';
import '../../todo/repository/todo_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final TodoRepository todoRepository;
  final AuthRepository authRepository;

  HomeBloc({
    required this.todoRepository,
    required this.authRepository,
  }) : super(HomeInitial()) {
    on<HomeLoadRequested>((event, emit) async {
      emit(HomeLoading());
      try {
        final summary = await todoRepository.getSummary();
        final donePerDay = await todoRepository.getDonePerDay();
        final username = await authRepository.getUsername();

        emit(HomeLoaded(
          doneTasks: summary['done'] ?? 0,
          notDoneTasks: summary['notDone'] ?? 0,
          username: username,
          donePerDay: donePerDay,
        ));
      } catch (e) {
        emit(HomeError());
      }
    });
  }
}
