import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/bloc_observer.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/todo/repository/todo_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Setup Bloc Observer for debugging
  Bloc.observer = AppBlocObserver();

  // Initialize DB before app starts
  await DatabaseHelper.instance.database;
  
  // Initialize date formatting for 'id_ID'
  await initializeDateFormatting('id_ID', null);

  final authRepository = AuthRepository();
  final todoRepository = TodoRepository();

  runApp(
    AgendaNusantaraApp(
      authRepository: authRepository,
      todoRepository: todoRepository,
    ),
  );
}
