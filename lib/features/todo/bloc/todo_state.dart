import 'package:equatable/equatable.dart';
import '../models/todo_model.dart';

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object> get props => [];
}

class TodoInitial extends TodoState {}

class TodoLoading extends TodoState {}

class TodoLoaded extends TodoState {
  final List<TodoModel> todos;

  const TodoLoaded({required this.todos});

  @override
  List<Object> get props => [todos];
}

class TodoActionSuccess extends TodoState {}

class TodoActionFailure extends TodoState {
  final String message;

  const TodoActionFailure({required this.message});

  @override
  List<Object> get props => [message];
}
