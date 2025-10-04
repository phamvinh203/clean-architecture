import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_event.dart';

part 'todo_event.freezed.dart';

abstract class TodoEvent extends BaseBlocEvent {
  const TodoEvent();
}

@freezed
class TitleTextFieldChanged extends TodoEvent with _$TitleTextFieldChanged {
  const factory TitleTextFieldChanged({
    required String title,
  }) = _TitleTextFieldChanged;
}

@freezed
class DescriptionTextFieldChanged extends TodoEvent with _$DescriptionTextFieldChanged {
  const factory DescriptionTextFieldChanged({
    required String description,
  }) = _DescriptionTextFieldChanged;
}

@freezed
class DueDateChanged extends TodoEvent with _$DueDateChanged {
  const factory DueDateChanged({
    required DateTime? dueDate,
  }) = _DueDateChanged;
}

@freezed
class TodoStatusChanged extends TodoEvent with _$TodoStatusChanged {
  const factory TodoStatusChanged({
    required TaskStatus status,
  }) = _TodoStatusChanged;
}

@freezed
class TodoSubmitted extends TodoEvent with _$TodoSubmitted {
  const factory TodoSubmitted() = _TodoSubmitted;
}

@freezed
class TodoLoaded extends TodoEvent with _$TodoLoaded {
  const factory TodoLoaded() = _TodoLoaded;
}