import 'package:equatable/equatable.dart';
import '../models/todo_model.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object> get props => [];
}

class TodoLoadRequested extends TodoEvent {}

class TodoAddRequested extends TodoEvent {
  final TodoModel todo;

  const TodoAddRequested({required this.todo});

  @override
  List<Object> get props => [todo];
}

class TodoToggleDone extends TodoEvent {
  final int id;
  final bool isDone;

  const TodoToggleDone({required this.id, required this.isDone});

  @override
  List<Object> get props => [id, isDone];
}
