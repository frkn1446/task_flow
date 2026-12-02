// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Routine {

 String get id; String get title; RoutineKind get kind; RecurrenceRule get rule; LogicalDate get startDate; String get sortKey; DateTime get createdAt; DateTime get updatedAt; String? get notes; String? get emoji; int? get color;/// A repeating project job: the project it belongs to.
 String? get projectId; int? get estimateMin; int? get priority; LogicalDate? get endDate; TimeMode get timeMode; DayPart? get dayPart;/// Minutes after midnight when [timeMode] is exact.
 int? get exactTime; AdvanceMode get advanceMode; bool get carryOver; bool get continueOnLocked; bool get remind; bool get active;/// `visible_on` bit mask: 1 phone, 2 tablet, 4 desktop, 8 web.
 int get visibleOn;
/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineCopyWith<Routine> get copyWith => _$RoutineCopyWithImpl<Routine>(this as Routine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Routine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Routine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.rule, _this.rule) || other.rule == _this.rule)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.sortKey, _this.sortKey) || other.sortKey == _this.sortKey)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.estimateMin, _this.estimateMin) || other.estimateMin == _this.estimateMin)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.timeMode, _this.timeMode) || other.timeMode == _this.timeMode)&&(identical(other.dayPart, _this.dayPart) || other.dayPart == _this.dayPart)&&(identical(other.exactTime, _this.exactTime) || other.exactTime == _this.exactTime)&&(identical(other.advanceMode, _this.advanceMode) || other.advanceMode == _this.advanceMode)&&(identical(other.carryOver, _this.carryOver) || other.carryOver == _this.carryOver)&&(identical(other.continueOnLocked, _this.continueOnLocked) || other.continueOnLocked == _this.continueOnLocked)&&(identical(other.remind, _this.remind) || other.remind == _this.remind)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.visibleOn, _this.visibleOn) || other.visibleOn == _this.visibleOn));
}


@override
int get hashCode {
  final _this = this as Routine;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.kind,_this.rule,_this.startDate,_this.sortKey,_this.createdAt,_this.updatedAt,_this.notes,_this.emoji,_this.color,_this.projectId,_this.estimateMin,_this.priority,_this.endDate,_this.timeMode,_this.dayPart,_this.exactTime,_this.advanceMode,_this.carryOver,_this.continueOnLocked,_this.remind,_this.active,_this.visibleOn]);
}

@override
String toString() {
  final _this = this as Routine;
  return 'Routine(id: ${_this.id}, title: ${_this.title}, kind: ${_this.kind}, rule: ${_this.rule}, startDate: ${_this.startDate}, sortKey: ${_this.sortKey}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, notes: ${_this.notes}, emoji: ${_this.emoji}, color: ${_this.color}, projectId: ${_this.projectId}, estimateMin: ${_this.estimateMin}, priority: ${_this.priority}, endDate: ${_this.endDate}, timeMode: ${_this.timeMode}, dayPart: ${_this.dayPart}, exactTime: ${_this.exactTime}, advanceMode: ${_this.advanceMode}, carryOver: ${_this.carryOver}, continueOnLocked: ${_this.continueOnLocked}, remind: ${_this.remind}, active: ${_this.active}, visibleOn: ${_this.visibleOn})';
}


}

/// @nodoc
abstract mixin class $RoutineCopyWith<$Res>  {
  factory $RoutineCopyWith(Routine value, $Res Function(Routine) _then) = _$RoutineCopyWithImpl;
@useResult
$Res call({
 String id, String title, RoutineKind kind, RecurrenceRule rule, LogicalDate startDate, String sortKey, DateTime createdAt, DateTime updatedAt, String? notes, String? emoji, int? color, String? projectId, int? estimateMin, int? priority, LogicalDate? endDate, TimeMode timeMode, DayPart? dayPart, int? exactTime, AdvanceMode advanceMode, bool carryOver, bool continueOnLocked, bool remind, bool active, int visibleOn
});




}
/// @nodoc
class _$RoutineCopyWithImpl<$Res>
    implements $RoutineCopyWith<$Res> {
  _$RoutineCopyWithImpl(this._self, this._then);

  final Routine _self;
  final $Res Function(Routine) _then;

/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? rule = null,Object? startDate = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? notes = freezed,Object? emoji = freezed,Object? color = freezed,Object? projectId = freezed,Object? estimateMin = freezed,Object? priority = freezed,Object? endDate = freezed,Object? timeMode = null,Object? dayPart = freezed,Object? exactTime = freezed,Object? advanceMode = null,Object? carryOver = null,Object? continueOnLocked = null,Object? remind = null,Object? active = null,Object? visibleOn = null,}) {
  return _then(Routine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoutineKind,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as RecurrenceRule,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,estimateMin: freezed == estimateMin ? _self.estimateMin : estimateMin // ignore: cast_nullable_to_non_nullable
as int?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as LogicalDate?,timeMode: null == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode,dayPart: freezed == dayPart ? _self.dayPart : dayPart // ignore: cast_nullable_to_non_nullable
as DayPart?,exactTime: freezed == exactTime ? _self.exactTime : exactTime // ignore: cast_nullable_to_non_nullable
as int?,advanceMode: null == advanceMode ? _self.advanceMode : advanceMode // ignore: cast_nullable_to_non_nullable
as AdvanceMode,carryOver: null == carryOver ? _self.carryOver : carryOver // ignore: cast_nullable_to_non_nullable
as bool,continueOnLocked: null == continueOnLocked ? _self.continueOnLocked : continueOnLocked // ignore: cast_nullable_to_non_nullable
as bool,remind: null == remind ? _self.remind : remind // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,visibleOn: null == visibleOn ? _self.visibleOn : visibleOn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Routine].
extension RoutinePatterns on Routine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Routine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Routine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Routine value)  $default,){
final _that = this;
switch (_that) {
case _Routine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Routine value)?  $default,){
final _that = this;
switch (_that) {
case _Routine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  RoutineKind kind,  RecurrenceRule rule,  LogicalDate startDate,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? notes,  String? emoji,  int? color,  String? projectId,  int? estimateMin,  int? priority,  LogicalDate? endDate,  TimeMode timeMode,  DayPart? dayPart,  int? exactTime,  AdvanceMode advanceMode,  bool carryOver,  bool continueOnLocked,  bool remind,  bool active,  int visibleOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Routine() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.rule,_that.startDate,_that.sortKey,_that.createdAt,_that.updatedAt,_that.notes,_that.emoji,_that.color,_that.projectId,_that.estimateMin,_that.priority,_that.endDate,_that.timeMode,_that.dayPart,_that.exactTime,_that.advanceMode,_that.carryOver,_that.continueOnLocked,_that.remind,_that.active,_that.visibleOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  RoutineKind kind,  RecurrenceRule rule,  LogicalDate startDate,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? notes,  String? emoji,  int? color,  String? projectId,  int? estimateMin,  int? priority,  LogicalDate? endDate,  TimeMode timeMode,  DayPart? dayPart,  int? exactTime,  AdvanceMode advanceMode,  bool carryOver,  bool continueOnLocked,  bool remind,  bool active,  int visibleOn)  $default,) {final _that = this;
switch (_that) {
case _Routine():
return $default(_that.id,_that.title,_that.kind,_that.rule,_that.startDate,_that.sortKey,_that.createdAt,_that.updatedAt,_that.notes,_that.emoji,_that.color,_that.projectId,_that.estimateMin,_that.priority,_that.endDate,_that.timeMode,_that.dayPart,_that.exactTime,_that.advanceMode,_that.carryOver,_that.continueOnLocked,_that.remind,_that.active,_that.visibleOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  RoutineKind kind,  RecurrenceRule rule,  LogicalDate startDate,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  String? notes,  String? emoji,  int? color,  String? projectId,  int? estimateMin,  int? priority,  LogicalDate? endDate,  TimeMode timeMode,  DayPart? dayPart,  int? exactTime,  AdvanceMode advanceMode,  bool carryOver,  bool continueOnLocked,  bool remind,  bool active,  int visibleOn)?  $default,) {final _that = this;
switch (_that) {
case _Routine() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.rule,_that.startDate,_that.sortKey,_that.createdAt,_that.updatedAt,_that.notes,_that.emoji,_that.color,_that.projectId,_that.estimateMin,_that.priority,_that.endDate,_that.timeMode,_that.dayPart,_that.exactTime,_that.advanceMode,_that.carryOver,_that.continueOnLocked,_that.remind,_that.active,_that.visibleOn);case _:
  return null;

}
}

}

/// @nodoc


class _Routine extends Routine {
  const _Routine({required this.id, required this.title, required this.kind, required this.rule, required this.startDate, required this.sortKey, required this.createdAt, required this.updatedAt, this.notes, this.emoji, this.color, this.projectId, this.estimateMin, this.priority, this.endDate, this.timeMode = TimeMode.none, this.dayPart, this.exactTime, this.advanceMode = AdvanceMode.manual, this.carryOver = false, this.continueOnLocked = false, this.remind = false, this.active = true, this.visibleOn = 15}): super._();
  

@override final  String id;
@override final  String title;
@override final  RoutineKind kind;
@override final  RecurrenceRule rule;
@override final  LogicalDate startDate;
@override final  String sortKey;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? notes;
@override final  String? emoji;
@override final  int? color;
/// A repeating project job: the project it belongs to.
@override final  String? projectId;
@override final  int? estimateMin;
@override final  int? priority;
@override final  LogicalDate? endDate;
@override@JsonKey() final  TimeMode timeMode;
@override final  DayPart? dayPart;
/// Minutes after midnight when [timeMode] is exact.
@override final  int? exactTime;
@override@JsonKey() final  AdvanceMode advanceMode;
@override@JsonKey() final  bool carryOver;
@override@JsonKey() final  bool continueOnLocked;
@override@JsonKey() final  bool remind;
@override@JsonKey() final  bool active;
/// `visible_on` bit mask: 1 phone, 2 tablet, 4 desktop, 8 web.
@override@JsonKey() final  int visibleOn;

/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutineCopyWith<_Routine> get copyWith => __$RoutineCopyWithImpl<_Routine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Routine&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.rule, rule) || other.rule == rule)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.sortKey, sortKey) || other.sortKey == sortKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.color, color) || other.color == color)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.estimateMin, estimateMin) || other.estimateMin == estimateMin)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.timeMode, timeMode) || other.timeMode == timeMode)&&(identical(other.dayPart, dayPart) || other.dayPart == dayPart)&&(identical(other.exactTime, exactTime) || other.exactTime == exactTime)&&(identical(other.advanceMode, advanceMode) || other.advanceMode == advanceMode)&&(identical(other.carryOver, carryOver) || other.carryOver == carryOver)&&(identical(other.continueOnLocked, continueOnLocked) || other.continueOnLocked == continueOnLocked)&&(identical(other.remind, remind) || other.remind == remind)&&(identical(other.active, active) || other.active == active)&&(identical(other.visibleOn, visibleOn) || other.visibleOn == visibleOn));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,kind,rule,startDate,sortKey,createdAt,updatedAt,notes,emoji,color,projectId,estimateMin,priority,endDate,timeMode,dayPart,exactTime,advanceMode,carryOver,continueOnLocked,remind,active,visibleOn]);
}

@override
String toString() {
    return 'Routine(id: $id, title: $title, kind: $kind, rule: $rule, startDate: $startDate, sortKey: $sortKey, createdAt: $createdAt, updatedAt: $updatedAt, notes: $notes, emoji: $emoji, color: $color, projectId: $projectId, estimateMin: $estimateMin, priority: $priority, endDate: $endDate, timeMode: $timeMode, dayPart: $dayPart, exactTime: $exactTime, advanceMode: $advanceMode, carryOver: $carryOver, continueOnLocked: $continueOnLocked, remind: $remind, active: $active, visibleOn: $visibleOn)';
}


}

/// @nodoc
abstract mixin class _$RoutineCopyWith<$Res> implements $RoutineCopyWith<$Res> {
  factory _$RoutineCopyWith(_Routine value, $Res Function(_Routine) _then) = __$RoutineCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, RoutineKind kind, RecurrenceRule rule, LogicalDate startDate, String sortKey, DateTime createdAt, DateTime updatedAt, String? notes, String? emoji, int? color, String? projectId, int? estimateMin, int? priority, LogicalDate? endDate, TimeMode timeMode, DayPart? dayPart, int? exactTime, AdvanceMode advanceMode, bool carryOver, bool continueOnLocked, bool remind, bool active, int visibleOn
});




}
/// @nodoc
class __$RoutineCopyWithImpl<$Res>
    implements _$RoutineCopyWith<$Res> {
  __$RoutineCopyWithImpl(this._self, this._then);

  final _Routine _self;
  final $Res Function(_Routine) _then;

/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? rule = null,Object? startDate = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? notes = freezed,Object? emoji = freezed,Object? color = freezed,Object? projectId = freezed,Object? estimateMin = freezed,Object? priority = freezed,Object? endDate = freezed,Object? timeMode = null,Object? dayPart = freezed,Object? exactTime = freezed,Object? advanceMode = null,Object? carryOver = null,Object? continueOnLocked = null,Object? remind = null,Object? active = null,Object? visibleOn = null,}) {
  return _then(_Routine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoutineKind,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as RecurrenceRule,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,estimateMin: freezed == estimateMin ? _self.estimateMin : estimateMin // ignore: cast_nullable_to_non_nullable
as int?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as LogicalDate?,timeMode: null == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode,dayPart: freezed == dayPart ? _self.dayPart : dayPart // ignore: cast_nullable_to_non_nullable
as DayPart?,exactTime: freezed == exactTime ? _self.exactTime : exactTime // ignore: cast_nullable_to_non_nullable
as int?,advanceMode: null == advanceMode ? _self.advanceMode : advanceMode // ignore: cast_nullable_to_non_nullable
as AdvanceMode,carryOver: null == carryOver ? _self.carryOver : carryOver // ignore: cast_nullable_to_non_nullable
as bool,continueOnLocked: null == continueOnLocked ? _self.continueOnLocked : continueOnLocked // ignore: cast_nullable_to_non_nullable
as bool,remind: null == remind ? _self.remind : remind // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,visibleOn: null == visibleOn ? _self.visibleOn : visibleOn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
