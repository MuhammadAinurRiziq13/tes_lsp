import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/repository/auth_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final AuthRepository authRepository;

  SettingsBloc({required this.authRepository}) : super(SettingsInitial()) {
    on<SettingsChangePasswordRequested>((event, emit) async {
      emit(SettingsLoading());
      try {
        final success = await authRepository.changePassword(
          event.currentPassword,
          event.newPassword,
        );

        if (success) {
          emit(SettingsPasswordChanged());
        } else {
          emit(const SettingsPasswordError(message: 'Password saat ini salah'));
        }
      } catch (e) {
        emit(SettingsPasswordError(message: e.toString()));
      }
    });
  }
}
