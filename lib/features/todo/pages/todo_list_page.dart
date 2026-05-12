import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../../../core/theme/app_theme.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  @override
  void initState() {
    super.initState();
    context.read<TodoBloc>().add(TodoLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas', style: TextStyle(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading || state is TodoInitial) {
            return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
          } else if (state is TodoActionFailure) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          } else if (state is TodoLoaded) {
            final todos = state.todos;
            if (todos.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_rounded, size: 80, color: Colors.grey.withOpacity(0.3)),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada tugas.\nTambahkan tugas baru dari Beranda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(24.0),
              itemCount: todos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final todo = todos[index];
                final bool isPenting = todo.category == 'penting';
                
                DateTime? dueDate;
                try {
                  dueDate = DateTime.parse(todo.dueDate);
                } catch (_) {}
                final dateStr = dueDate != null
                    ? DateFormat('dd MMM yyyy', 'id_ID').format(dueDate)
                    : todo.dueDate;

                final categoryColor = isPenting ? const Color(0xFFEF4444) : const Color(0xFF10B981);

                return Card(
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    onTap: () {
                      context.read<TodoBloc>().add(
                        TodoToggleDone(id: todo.id!, isDone: !todo.isDone),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              context.read<TodoBloc>().add(
                                TodoToggleDone(id: todo.id!, isDone: !todo.isDone),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: todo.isDone ? categoryColor : Colors.transparent,
                                border: Border.all(
                                  color: todo.isDone ? categoryColor : const Color(0xFFCBD5E1),
                                  width: 2,
                                ),
                              ),
                              child: todo.isDone
                                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  todo.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    decoration: todo.isDone ? TextDecoration.lineThrough : null,
                                    color: todo.isDone ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 12,
                                      color: todo.isDone ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      dateStr,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: todo.isDone ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: todo.isDone ? const Color(0xFFF1F5F9) : categoryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isPenting ? 'Penting' : 'Biasa',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: todo.isDone ? const Color(0xFF94A3B8) : categoryColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (todo.description.isNotEmpty && !todo.isDone) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    todo.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
