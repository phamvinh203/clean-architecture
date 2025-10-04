import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_state.dart';

part 'todo_state.freezed.dart';

@freezed
class TodoState extends BaseBlocState with _$TodoState {
  const factory TodoState({
    @Default('') String title,
    @Default('') String description,
    DateTime? dueDate,
    @Default(TaskStatus.todo) TaskStatus status,
    @Default([]) List<Map<String, dynamic>> todos,

  }) = _TodoState;
}
