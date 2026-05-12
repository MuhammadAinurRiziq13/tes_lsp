import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository todoRepository;

  TodoBloc({required this.todoRepository}) : super(TodoInitial()) {
    on<TodoLoadRequested>((event, emit) async {
      emit(TodoLoading());
      try {
        final todos = await todoRepository.getAllTodos();
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoActionFailure(message: e.toString()));
      }
    });

    on<TodoAddRequested>((event, emit) async {
      emit(TodoLoading());
      try {
        await todoRepository.insertTodo(event.todo);
        emit(TodoActionSuccess());
      } catch (e) {
        emit(TodoActionFailure(message: e.toString()));
      }
    });

    on<TodoToggleDone>((event, emit) async {
      try {
        await todoRepository.toggleDone(event.id, event.isDone);
        // Refresh after toggle
        add(TodoLoadRequested());
      } catch (e) {
        emit(TodoActionFailure(message: e.toString()));
      }
    });
  }
}
