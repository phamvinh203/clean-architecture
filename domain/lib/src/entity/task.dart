import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../domain.dart';

part 'task.freezed.dart';

@freezed
class Task with _$Task {
  const factory Task({
    @Default(Task.defaultId) int id,
    @Default(Task.defaultTitle) String title,
    @Default(Task.defaultDescription) String description,
    @Default(Task.defaultDueDate) DateTime? dueDate,
    @Default(Task.defaultCreateAt) DateTime? createAt,
    @Default(Task.defaultStatus) TaskStatus status,
  }) = _Task;

  static const defaultId = 0;
  static const defaultTitle = '';
  static const defaultDescription = '';
  static const defaultDueDate = null;
  static const defaultCreateAt = null;
  static const defaultStatus = TaskStatus.defaultValue;
}
