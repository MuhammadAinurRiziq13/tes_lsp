import 'package:equatable/equatable.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsPasswordChanged extends SettingsState {}

class SettingsPasswordError extends SettingsState {
  final String message;

  const SettingsPasswordError({required this.message});

  @override
  List<Object> get props => [message];
}
