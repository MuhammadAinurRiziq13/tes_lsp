import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/todo/repository/todo_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/todo/bloc/todo_bloc.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/auth/pages/login_page.dart';

class AgendaNusantaraApp extends StatelessWidget {
  final AuthRepository authRepository;
  final TodoRepository todoRepository;

  const AgendaNusantaraApp({
    super.key,
    required this.authRepository,
    required this.todoRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(authRepository: authRepository),
        ),
        BlocProvider<HomeBloc>(
          create: (context) => HomeBloc(
            authRepository: authRepository,
            todoRepository: todoRepository,
          ),
        ),
        BlocProvider<TodoBloc>(
          create: (context) => TodoBloc(todoRepository: todoRepository),
        ),
        BlocProvider<SettingsBloc>(
          create: (context) => SettingsBloc(authRepository: authRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Agenda Nusantara',
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('id', 'ID'),
        ],
        home: const LoginPage(),
      ),
    );
  }
}
