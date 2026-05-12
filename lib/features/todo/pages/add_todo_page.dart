import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../models/todo_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_toast.dart';

class AddTodoPage extends StatefulWidget {
  final String category; // 'penting' or 'biasa'

  const AddTodoPage({super.key, required this.category});

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _selectedDate;

  bool get _isPenting => widget.category == 'penting';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('id', 'ID'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _isPenting ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _onSave() {
    FocusScope.of(context).unfocus();
    final title = _titleController.text.trim();
    
    if (_selectedDate == null) {
      CustomToast.showError(context, 'Tanggal jatuh tempo harus dipilih');
      return;
    }
    
    if (title.isEmpty) {
      CustomToast.showError(context, 'Judul tugas tidak boleh kosong');
      return;
    }

    final dueDateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final createdAtStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final todo = TodoModel(
      title: title,
      description: _descController.text.trim(),
      dueDate: dueDateStr,
      category: widget.category,
      createdAt: createdAtStr,
    );

    context.read<TodoBloc>().add(TodoAddRequested(todo: todo));
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = _isPenting ? const Color(0xFFEF4444) : const Color(0xFF10B981);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isPenting ? 'Tugas Penting' : 'Tugas Biasa',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: themeColor,
      ),
      body: BlocListener<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state is TodoActionSuccess) {
            CustomToast.showSuccess(context, 'Tugas berhasil disimpan!');
            Navigator.pop(context);
          } else if (state is TodoActionFailure) {
            CustomToast.showError(context, state.message);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'TANGGAL JATUH TEMPO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, color: themeColor),
                      const SizedBox(width: 12),
                      Text(
                        _selectedDate == null
                            ? 'Pilih tanggal'
                            : DateFormat('dd MMMM yyyy', 'id_ID').format(_selectedDate!),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _selectedDate == null ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'JUDUL TUGAS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: _isPenting ? 'Contoh: Submit laporan' : 'Contoh: Beli buah',
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'DESKRIPSI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Jelaskan tugas secara singkat...',
                ),
              ),
              const SizedBox(height: 48),
              BlocBuilder<TodoBloc, TodoState>(
                builder: (context, state) {
                  if (state is TodoLoading) {
                    return Center(child: CircularProgressIndicator(color: themeColor));
                  }
                  return ElevatedButton(
                    onPressed: _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                    ),
                    child: const Text('SIMPAN TUGAS'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
