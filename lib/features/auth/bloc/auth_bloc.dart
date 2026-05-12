import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final bool success = await authRepository.login(event.username, event.password);
        if (success) {
          emit(AuthSuccess());
        } else {
          emit(const AuthFailure(message: 'Username atau password salah'));
        }
      } catch (e) {
        emit(AuthFailure(message: e.toString()));
      }
    });
  }
}
