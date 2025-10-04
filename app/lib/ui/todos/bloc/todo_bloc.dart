import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app.dart';
import 'todo.dart';

@Injectable()
class TodoBloc extends BaseBloc<TodoEvent, TodoState> {
  TodoBloc() : super(const TodoState()) {
    on<TitleTextFieldChanged>(
      _onTitleTextFieldChanged,
      transformer: distinct(),
    );
    on<DescriptionTextFieldChanged>(
      _onDescriptionTextFieldChanged,
      transformer: distinct(),
    );

    on<DueDateChanged>(
      _onDueDateChanged,
      transformer: distinct(),
    );

    on<TodoStatusChanged>(
      _onStatusChanged,
      transformer: distinct(),
    );

    on<TodoSubmitted>(
      _onSubmitted,
    );



  }


  void _onTitleTextFieldChanged(TitleTextFieldChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(
      title: event.title,
    ));
  }

  void _onDescriptionTextFieldChanged(DescriptionTextFieldChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(
      description: event.description,  
    ));
  }

  void _onDueDateChanged(DueDateChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(
      dueDate: event.dueDate,

    ));
  }

  void _onStatusChanged(TodoStatusChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(
      status: event.status,
    ));
  }
  
  // Load todo list từ local
  Future<void> _onLoaded(TodoLoaded event, Emitter<TodoState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final todosString = prefs.getString('todos');
    List<Map<String, dynamic>> todos = [];
    if (todosString != null) {
      todos = List<Map<String, dynamic>>.from(jsonDecode(todosString));
    }
    emit(state.copyWith(todos: todos));
  }

  // Lưu todo
  Future<void> _onSubmitted(TodoSubmitted event, Emitter<TodoState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final todosString = prefs.getString('todos');
    List<Map<String, dynamic>> todos = [];

    if (todosString != null) {
      todos = List<Map<String, dynamic>>.from(jsonDecode(todosString));
    }

    final newTodo = {
      'title': state.title,
      'description': state.description,
      'dueDate': state.dueDate?.toIso8601String(),
      'status': state.status.name,
    };
    todos.add(newTodo);
    await prefs.setString('todos', jsonEncode(todos));

    emit(state.copyWith(
      title: '',
      description: '',
      dueDate: null,
      status: TaskStatus.todo,
      todos: todos,
    ));
  }
}
