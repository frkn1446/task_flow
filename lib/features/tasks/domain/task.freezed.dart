// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Task {

 String get id; String get title; String get sortKey; DateTime get createdAt; DateTime get updatedAt;/// `null` = Inbox.
 String? get projectId; TaskStatus get status; String? get notes; String? get url;/// Minutes; blank means the default duration applies.
 int? get estimateMin;/// Canonical 1–4 (ENGINES §9).
 int? get priority; LogicalDate? get deadline; LogicalDate? get plannedDate; TaskEnergy? get energy; int? get contextMask;/// Index into the project palette.
 int? get color; String? get emoji; DateTime? get doneAt; String? get targetUnit; double? get targetTotal;/// The logical day the target was entered (pace start, DNT-29).
 LogicalDate? get targetStart; int get postponeCount; bool get repeatable; bool get localOnly; int get visibleOn;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Task;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.sortKey, _this.sortKey) || other.sortKey == _this.sortKey)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.estimateMin, _this.estimateMin) || other.estimateMin == _this.estimateMin)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.plannedDate, _this.plannedDate) || other.plannedDate == _this.plannedDate)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.contextMask, _this.contextMask) || other.contextMask == _this.contextMask)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.doneAt, _this.doneAt) || other.doneAt == _this.doneAt)&&(identical(other.targetUnit, _this.targetUnit) || other.targetUnit == _this.targetUnit)&&(identical(other.targetTotal, _this.targetTotal) || other.targetTotal == _this.targetTotal)&&(identical(other.targetStart, _this.targetStart) || other.targetStart == _this.targetStart)&&(identical(other.postponeCount, _this.postponeCount) || other.postponeCount == _this.postponeCount)&&(identical(other.repeatable, _this.repeatable) || other.repeatable == _this.repeatable)&&(identical(other.localOnly, _this.localOnly) || other.localOnly == _this.localOnly)&&(identical(other.visibleOn, _this.visibleOn) || other.visibleOn == _this.visibleOn));
}


@override
int get hashCode {
  final _this = this as Task;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.sortKey,_this.createdAt,_this.updatedAt,_this.projectId,_this.status,_this.notes,_this.url,_this.estimateMin,_this.priority,_this.deadline,_this.plannedDate,_this.energy,_this.contextMask,_this.color,_this.emoji,_this.doneAt,_this.targetUnit,_this.targetTotal,_this.targetStart,_this.postponeCount,_this.repeatable,_this.localOnly,_this.visibleOn]);
}

@override
String toString() {
  final _this = this as Task;
  return 'Task(id: ${_this.id}, title: ${_this.title}, sortKey: ${_this.sortKey}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, projectId: ${_this.projectId}, status: ${_this.status}, notes: ${_this.notes}, url: ${_this.url}, estimateMin: ${_this.estimateMin}, priority: ${_this.priority}, deadline: ${_this.deadline}, plannedDate: ${_this.plannedDate}, energy: ${_this.energy}, contextMask: ${_this.contextMask}, color: ${_this.color}, emoji: ${_this.emoji}, doneAt: ${_this.doneAt}, targetUnit: ${_this.targetUnit}, targetTotal: ${_this.targetTotal}, targetStart: ${_this.targetStart}, postponeCount: ${_this.postponeCount}, repeatable: ${_this.repeatable}, localOnly: ${_this.localOnly}, visibleOn: ${_this.visibleOn})';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
 String id, String title, String sortKey, DateTime createdAt, DateTime updatedAt, String? projectId, TaskStatus status, String? notes, String? url, int? estimateMin, int? priority, LogicalDate? deadline, LogicalDate? plannedDate, TaskEnergy? energy, int? contextMask, int? color, String? emoji, DateTime? doneAt, String? targetUnit, double? targetTotal, LogicalDate? targetStart, int postponeCount, bool repeatable, bool localOnly, int visibleOn
});




}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? projectId = freezed,Object? status = null,Object? notes = freezed,Object? url = freezed,Object? estimateMin = freezed,Object? priority = freezed,Object? deadline = freezed,Object? plannedDate = freezed,Object? energy = freezed,Object? contextMask = freezed,Object? color = freezed,Object? emoji = freezed,Object? doneAt = freezed,Object? targetUnit = freezed,Object? targetTotal = freezed,Object? targetStart = freezed,Object? postponeCount = null,Object? repeatable = null,Object? localOnly = null,Object? visibleOn = null,}) {
  return _then(Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,estimateMin: freezed == estimateMin ? _self.estimateMin : estimateMin // ignore: cast_nullable_to_non_nullable
as int?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as LogicalDate?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as LogicalDate?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as TaskEnergy?,contextMask: freezed == contextMask ? _self.contextMask : contextMask // ignore: cast_nullable_to_non_nullable
as int?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,targetUnit: freezed == targetUnit ? _self.targetUnit : targetUnit // ignore: cast_nullable_to_non_nullable
as String?,targetTotal: freezed == targetTotal ? _self.targetTotal : targetTotal // ignore: cast_nullable_to_non_nullable
as double?,targetStart: freezed == targetStart ? _self.targetStart : targetStart // ignore: cast_nullable_to_non_nullable
as LogicalDate?,postponeCount: null == postponeCount ? _self.postponeCount : postponeCount // ignore: cast_nullable_to_non_nullable
as int,repeatable: null == repeatable ? _self.repeatable : repeatable // ignore: cast_nullable_to_non_nullable
as bool,localOnly: null == localOnly ? _self.localOnly : localOnly // ignore: cast_nullable_to_non_nullable
as bool,visibleOn: null == visibleOn ? _self.visibleOn : visibleOn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? projectId,  TaskStatus status,  String? notes,  String? url,  int? estimateMin,  int? priority,  LogicalDate? deadline,  LogicalDate? plannedDate,  TaskEnergy? energy,  int? contextMask,  int? color,  String? emoji,  DateTime? doneAt,  String? targetUnit,  double? targetTotal,  LogicalDate? targetStart,  int postponeCount,  bool repeatable,  bool localOnly,  int visibleOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.sortKey,_that.createdAt,_that.updatedAt,_that.projectId,_that.status,_that.notes,_that.url,_that.estimateMin,_that.priority,_that.deadline,_that.plannedDate,_that.energy,_that.contextMask,_that.color,_that.emoji,_that.doneAt,_that.targetUnit,_that.targetTotal,_that.targetStart,_that.postponeCount,_that.repeatable,_that.localOnly,_that.visibleOn);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? projectId,  TaskStatus status,  String? notes,  String? url,  int? estimateMin,  int? priority,  LogicalDate? deadline,  LogicalDate? plannedDate,  TaskEnergy? energy,  int? contextMask,  int? color,  String? emoji,  DateTime? doneAt,  String? targetUnit,  double? targetTotal,  LogicalDate? targetStart,  int postponeCount,  bool repeatable,  bool localOnly,  int visibleOn)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.title,_that.sortKey,_that.createdAt,_that.updatedAt,_that.projectId,_that.status,_that.notes,_that.url,_that.estimateMin,_that.priority,_that.deadline,_that.plannedDate,_that.energy,_that.contextMask,_that.color,_that.emoji,_that.doneAt,_that.targetUnit,_that.targetTotal,_that.targetStart,_that.postponeCount,_that.repeatable,_that.localOnly,_that.visibleOn);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? projectId,  TaskStatus status,  String? notes,  String? url,  int? estimateMin,  int? priority,  LogicalDate? deadline,  LogicalDate? plannedDate,  TaskEnergy? energy,  int? contextMask,  int? color,  String? emoji,  DateTime? doneAt,  String? targetUnit,  double? targetTotal,  LogicalDate? targetStart,  int postponeCount,  bool repeatable,  bool localOnly,  int visibleOn)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.sortKey,_that.createdAt,_that.updatedAt,_that.projectId,_that.status,_that.notes,_that.url,_that.estimateMin,_that.priority,_that.deadline,_that.plannedDate,_that.energy,_that.contextMask,_that.color,_that.emoji,_that.doneAt,_that.targetUnit,_that.targetTotal,_that.targetStart,_that.postponeCount,_that.repeatable,_that.localOnly,_that.visibleOn);case _:
  return null;

}
}

}

/// @nodoc


class _Task extends Task {
  const _Task({required this.id, required this.title, required this.sortKey, required this.createdAt, required this.updatedAt, this.projectId, this.status = TaskStatus.open, this.notes, this.url, this.estimateMin, this.priority, this.deadline, this.plannedDate, this.energy, this.contextMask, this.color, this.emoji, this.doneAt, this.targetUnit, this.targetTotal, this.targetStart, this.postponeCount = 0, this.repeatable = false, this.localOnly = false, this.visibleOn = DeviceVisibility.allDevices}): super._();
  

@override final  String id;
@override final  String title;
@override final  String sortKey;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// `null` = Inbox.
@override final  String? projectId;
@override@JsonKey() final  TaskStatus status;
@override final  String? notes;
@override final  String? url;
/// Minutes; blank means the default duration applies.
@override final  int? estimateMin;
/// Canonical 1–4 (ENGINES §9).
@override final  int? priority;
@override final  LogicalDate? deadline;
@override final  LogicalDate? plannedDate;
@override final  TaskEnergy? energy;
@override final  int? contextMask;
/// Index into the project palette.
@override final  int? color;
@override final  String? emoji;
@override final  DateTime? doneAt;
@override final  String? targetUnit;
@override final  double? targetTotal;
/// The logical day the target was entered (pace start, DNT-29).
@override final  LogicalDate? targetStart;
@override@JsonKey() final  int postponeCount;
@override@JsonKey() final  bool repeatable;
@override@JsonKey() final  bool localOnly;
@override@JsonKey() final  int visibleOn;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.sortKey, sortKey) || other.sortKey == sortKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.url, url) || other.url == url)&&(identical(other.estimateMin, estimateMin) || other.estimateMin == estimateMin)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&(identical(other.energy, energy) || other.energy == energy)&&(identical(other.contextMask, contextMask) || other.contextMask == contextMask)&&(identical(other.color, color) || other.color == color)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.doneAt, doneAt) || other.doneAt == doneAt)&&(identical(other.targetUnit, targetUnit) || other.targetUnit == targetUnit)&&(identical(other.targetTotal, targetTotal) || other.targetTotal == targetTotal)&&(identical(other.targetStart, targetStart) || other.targetStart == targetStart)&&(identical(other.postponeCount, postponeCount) || other.postponeCount == postponeCount)&&(identical(other.repeatable, repeatable) || other.repeatable == repeatable)&&(identical(other.localOnly, localOnly) || other.localOnly == localOnly)&&(identical(other.visibleOn, visibleOn) || other.visibleOn == visibleOn));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,sortKey,createdAt,updatedAt,projectId,status,notes,url,estimateMin,priority,deadline,plannedDate,energy,contextMask,color,emoji,doneAt,targetUnit,targetTotal,targetStart,postponeCount,repeatable,localOnly,visibleOn]);
}

@override
String toString() {
    return 'Task(id: $id, title: $title, sortKey: $sortKey, createdAt: $createdAt, updatedAt: $updatedAt, projectId: $projectId, status: $status, notes: $notes, url: $url, estimateMin: $estimateMin, priority: $priority, deadline: $deadline, plannedDate: $plannedDate, energy: $energy, contextMask: $contextMask, color: $color, emoji: $emoji, doneAt: $doneAt, targetUnit: $targetUnit, targetTotal: $targetTotal, targetStart: $targetStart, postponeCount: $postponeCount, repeatable: $repeatable, localOnly: $localOnly, visibleOn: $visibleOn)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String sortKey, DateTime createdAt, DateTime updatedAt, String? projectId, TaskStatus status, String? notes, String? url, int? estimateMin, int? priority, LogicalDate? deadline, LogicalDate? plannedDate, TaskEnergy? energy, int? contextMask, int? color, String? emoji, DateTime? doneAt, String? targetUnit, double? targetTotal, LogicalDate? targetStart, int postponeCount, bool repeatable, bool localOnly, int visibleOn
});




}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? projectId = freezed,Object? status = null,Object? notes = freezed,Object? url = freezed,Object? estimateMin = freezed,Object? priority = freezed,Object? deadline = freezed,Object? plannedDate = freezed,Object? energy = freezed,Object? contextMask = freezed,Object? color = freezed,Object? emoji = freezed,Object? doneAt = freezed,Object? targetUnit = freezed,Object? targetTotal = freezed,Object? targetStart = freezed,Object? postponeCount = null,Object? repeatable = null,Object? localOnly = null,Object? visibleOn = null,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,estimateMin: freezed == estimateMin ? _self.estimateMin : estimateMin // ignore: cast_nullable_to_non_nullable
as int?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as LogicalDate?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as LogicalDate?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as TaskEnergy?,contextMask: freezed == contextMask ? _self.contextMask : contextMask // ignore: cast_nullable_to_non_nullable
as int?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,targetUnit: freezed == targetUnit ? _self.targetUnit : targetUnit // ignore: cast_nullable_to_non_nullable
as String?,targetTotal: freezed == targetTotal ? _self.targetTotal : targetTotal // ignore: cast_nullable_to_non_nullable
as double?,targetStart: freezed == targetStart ? _self.targetStart : targetStart // ignore: cast_nullable_to_non_nullable
as LogicalDate?,postponeCount: null == postponeCount ? _self.postponeCount : postponeCount // ignore: cast_nullable_to_non_nullable
as int,repeatable: null == repeatable ? _self.repeatable : repeatable // ignore: cast_nullable_to_non_nullable
as bool,localOnly: null == localOnly ? _self.localOnly : localOnly // ignore: cast_nullable_to_non_nullable
as bool,visibleOn: null == visibleOn ? _self.visibleOn : visibleOn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ChecklistItem {

 String get id; String get taskId; String get title; String get sortKey; bool get done; DateTime? get doneAt;
/// Create a copy of ChecklistItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistItemCopyWith<ChecklistItem> get copyWith => _$ChecklistItemCopyWithImpl<ChecklistItem>(this as ChecklistItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChecklistItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChecklistItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.sortKey, _this.sortKey) || other.sortKey == _this.sortKey)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.doneAt, _this.doneAt) || other.doneAt == _this.doneAt));
}


@override
int get hashCode {
  final _this = this as ChecklistItem;
  return Object.hash(runtimeType,_this.id,_this.taskId,_this.title,_this.sortKey,_this.done,_this.doneAt);
}

@override
String toString() {
  final _this = this as ChecklistItem;
  return 'ChecklistItem(id: ${_this.id}, taskId: ${_this.taskId}, title: ${_this.title}, sortKey: ${_this.sortKey}, done: ${_this.done}, doneAt: ${_this.doneAt})';
}


}

/// @nodoc
abstract mixin class $ChecklistItemCopyWith<$Res>  {
  factory $ChecklistItemCopyWith(ChecklistItem value, $Res Function(ChecklistItem) _then) = _$ChecklistItemCopyWithImpl;
@useResult
$Res call({
 String id, String taskId, String title, String sortKey, bool done, DateTime? doneAt
});




}
/// @nodoc
class _$ChecklistItemCopyWithImpl<$Res>
    implements $ChecklistItemCopyWith<$Res> {
  _$ChecklistItemCopyWithImpl(this._self, this._then);

  final ChecklistItem _self;
  final $Res Function(ChecklistItem) _then;

/// Create a copy of ChecklistItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? taskId = null,Object? title = null,Object? sortKey = null,Object? done = null,Object? doneAt = freezed,}) {
  return _then(ChecklistItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChecklistItem].
extension ChecklistItemPatterns on ChecklistItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChecklistItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChecklistItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChecklistItem value)  $default,){
final _that = this;
switch (_that) {
case _ChecklistItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChecklistItem value)?  $default,){
final _that = this;
switch (_that) {
case _ChecklistItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String taskId,  String title,  String sortKey,  bool done,  DateTime? doneAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChecklistItem() when $default != null:
return $default(_that.id,_that.taskId,_that.title,_that.sortKey,_that.done,_that.doneAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String taskId,  String title,  String sortKey,  bool done,  DateTime? doneAt)  $default,) {final _that = this;
switch (_that) {
case _ChecklistItem():
return $default(_that.id,_that.taskId,_that.title,_that.sortKey,_that.done,_that.doneAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String taskId,  String title,  String sortKey,  bool done,  DateTime? doneAt)?  $default,) {final _that = this;
switch (_that) {
case _ChecklistItem() when $default != null:
return $default(_that.id,_that.taskId,_that.title,_that.sortKey,_that.done,_that.doneAt);case _:
  return null;

}
}

}

/// @nodoc


class _ChecklistItem implements ChecklistItem {
  const _ChecklistItem({required this.id, required this.taskId, required this.title, required this.sortKey, this.done = false, this.doneAt});
  

@override final  String id;
@override final  String taskId;
@override final  String title;
@override final  String sortKey;
@override@JsonKey() final  bool done;
@override final  DateTime? doneAt;

/// Create a copy of ChecklistItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChecklistItemCopyWith<_ChecklistItem> get copyWith => __$ChecklistItemCopyWithImpl<_ChecklistItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChecklistItem&&(identical(other.id, id) || other.id == id)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.title, title) || other.title == title)&&(identical(other.sortKey, sortKey) || other.sortKey == sortKey)&&(identical(other.done, done) || other.done == done)&&(identical(other.doneAt, doneAt) || other.doneAt == doneAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,taskId,title,sortKey,done,doneAt);
}

@override
String toString() {
    return 'ChecklistItem(id: $id, taskId: $taskId, title: $title, sortKey: $sortKey, done: $done, doneAt: $doneAt)';
}


}

/// @nodoc
abstract mixin class _$ChecklistItemCopyWith<$Res> implements $ChecklistItemCopyWith<$Res> {
  factory _$ChecklistItemCopyWith(_ChecklistItem value, $Res Function(_ChecklistItem) _then) = __$ChecklistItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String taskId, String title, String sortKey, bool done, DateTime? doneAt
});




}
/// @nodoc
class __$ChecklistItemCopyWithImpl<$Res>
    implements _$ChecklistItemCopyWith<$Res> {
  __$ChecklistItemCopyWithImpl(this._self, this._then);

  final _ChecklistItem _self;
  final $Res Function(_ChecklistItem) _then;

/// Create a copy of ChecklistItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? taskId = null,Object? title = null,Object? sortKey = null,Object? done = null,Object? doneAt = freezed,}) {
  return _then(_ChecklistItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$Tag {

 String get id; String get name; int? get color;
/// Create a copy of Tag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagCopyWith<Tag> get copyWith => _$TagCopyWithImpl<Tag>(this as Tag, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Tag;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tag&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color));
}


@override
int get hashCode {
  final _this = this as Tag;
  return Object.hash(runtimeType,_this.id,_this.name,_this.color);
}

@override
String toString() {
  final _this = this as Tag;
  return 'Tag(id: ${_this.id}, name: ${_this.name}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $TagCopyWith<$Res>  {
  factory $TagCopyWith(Tag value, $Res Function(Tag) _then) = _$TagCopyWithImpl;
@useResult
$Res call({
 String id, String name, int? color
});




}
/// @nodoc
class _$TagCopyWithImpl<$Res>
    implements $TagCopyWith<$Res> {
  _$TagCopyWithImpl(this._self, this._then);

  final Tag _self;
  final $Res Function(Tag) _then;

/// Create a copy of Tag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? color = freezed,}) {
  return _then(Tag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Tag].
extension TagPatterns on Tag {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tag() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tag value)  $default,){
final _that = this;
switch (_that) {
case _Tag():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tag value)?  $default,){
final _that = this;
switch (_that) {
case _Tag() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int? color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tag() when $default != null:
return $default(_that.id,_that.name,_that.color);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int? color)  $default,) {final _that = this;
switch (_that) {
case _Tag():
return $default(_that.id,_that.name,_that.color);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int? color)?  $default,) {final _that = this;
switch (_that) {
case _Tag() when $default != null:
return $default(_that.id,_that.name,_that.color);case _:
  return null;

}
}

}

/// @nodoc


class _Tag implements Tag {
  const _Tag({required this.id, required this.name, this.color});
  

@override final  String id;
@override final  String name;
@override final  int? color;

/// Create a copy of Tag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagCopyWith<_Tag> get copyWith => __$TagCopyWithImpl<_Tag>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,color);
}

@override
String toString() {
    return 'Tag(id: $id, name: $name, color: $color)';
}


}

/// @nodoc
abstract mixin class _$TagCopyWith<$Res> implements $TagCopyWith<$Res> {
  factory _$TagCopyWith(_Tag value, $Res Function(_Tag) _then) = __$TagCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int? color
});




}
/// @nodoc
class __$TagCopyWithImpl<$Res>
    implements _$TagCopyWith<$Res> {
  __$TagCopyWithImpl(this._self, this._then);

  final _Tag _self;
  final $Res Function(_Tag) _then;

/// Create a copy of Tag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? color = freezed,}) {
  return _then(_Tag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
