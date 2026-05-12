import 'package:equatable/equatable.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final int doneTasks;
  final int notDoneTasks;
  final String username;
  final Map<String, int> donePerDay;

  const HomeLoaded({
    required this.doneTasks,
    required this.notDoneTasks,
    required this.username,
    required this.donePerDay,
  });

  @override
  List<Object> get props => [doneTasks, notDoneTasks, username, donePerDay];
}

class HomeError extends HomeState {}
