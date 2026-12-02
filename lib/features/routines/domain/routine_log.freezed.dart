// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_log.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutineLog {

 String get id; String get routineId; LogicalDate get date; RoutineOutcome get outcome; DateTime? get completedAt; StepProgress get progress;
/// Create a copy of RoutineLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineLogCopyWith<RoutineLog> get copyWith => _$RoutineLogCopyWithImpl<RoutineLog>(this as RoutineLog, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoutineLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineLog&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.routineId, _this.routineId) || other.routineId == _this.routineId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.progress, _this.progress) || other.progress == _this.progress));
}


@override
int get hashCode {
  final _this = this as RoutineLog;
  return Object.hash(runtimeType,_this.id,_this.routineId,_this.date,_this.outcome,_this.completedAt,_this.progress);
}

@override
String toString() {
  final _this = this as RoutineLog;
  return 'RoutineLog(id: ${_this.id}, routineId: ${_this.routineId}, date: ${_this.date}, outcome: ${_this.outcome}, completedAt: ${_this.completedAt}, progress: ${_this.progress})';
}


}

/// @nodoc
abstract mixin class $RoutineLogCopyWith<$Res>  {
  factory $RoutineLogCopyWith(RoutineLog value, $Res Function(RoutineLog) _then) = _$RoutineLogCopyWithImpl;
@useResult
$Res call({
 String id, String routineId, LogicalDate date, RoutineOutcome outcome, DateTime? completedAt, StepProgress progress
});




}
/// @nodoc
class _$RoutineLogCopyWithImpl<$Res>
    implements $RoutineLogCopyWith<$Res> {
  _$RoutineLogCopyWithImpl(this._self, this._then);

  final RoutineLog _self;
  final $Res Function(RoutineLog) _then;

/// Create a copy of RoutineLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? routineId = null,Object? date = null,Object? outcome = null,Object? completedAt = freezed,Object? progress = null,}) {
  return _then(RoutineLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LogicalDate,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as RoutineOutcome,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as StepProgress,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutineLog].
extension RoutineLogPatterns on RoutineLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutineLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutineLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutineLog value)  $default,){
final _that = this;
switch (_that) {
case _RoutineLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutineLog value)?  $default,){
final _that = this;
switch (_that) {
case _RoutineLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String routineId,  LogicalDate date,  RoutineOutcome outcome,  DateTime? completedAt,  StepProgress progress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutineLog() when $default != null:
return $default(_that.id,_that.routineId,_that.date,_that.outcome,_that.completedAt,_that.progress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String routineId,  LogicalDate date,  RoutineOutcome outcome,  DateTime? completedAt,  StepProgress progress)  $default,) {final _that = this;
switch (_that) {
case _RoutineLog():
return $default(_that.id,_that.routineId,_that.date,_that.outcome,_that.completedAt,_that.progress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String routineId,  LogicalDate date,  RoutineOutcome outcome,  DateTime? completedAt,  StepProgress progress)?  $default,) {final _that = this;
switch (_that) {
case _RoutineLog() when $default != null:
return $default(_that.id,_that.routineId,_that.date,_that.outcome,_that.completedAt,_that.progress);case _:
  return null;

}
}

}

/// @nodoc


class _RoutineLog implements RoutineLog {
  const _RoutineLog({required this.id, required this.routineId, required this.date, required this.outcome, this.completedAt, this.progress = StepProgress.empty});
  

@override final  String id;
@override final  String routineId;
@override final  LogicalDate date;
@override final  RoutineOutcome outcome;
@override final  DateTime? completedAt;
@override@JsonKey() final  StepProgress progress;

/// Create a copy of RoutineLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutineLogCopyWith<_RoutineLog> get copyWith => __$RoutineLogCopyWithImpl<_RoutineLog>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutineLog&&(identical(other.id, id) || other.id == id)&&(identical(other.routineId, routineId) || other.routineId == routineId)&&(identical(other.date, date) || other.date == date)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,routineId,date,outcome,completedAt,progress);
}

@override
String toString() {
    return 'RoutineLog(id: $id, routineId: $routineId, date: $date, outcome: $outcome, completedAt: $completedAt, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$RoutineLogCopyWith<$Res> implements $RoutineLogCopyWith<$Res> {
  factory _$RoutineLogCopyWith(_RoutineLog value, $Res Function(_RoutineLog) _then) = __$RoutineLogCopyWithImpl;
@override @useResult
$Res call({
 String id, String routineId, LogicalDate date, RoutineOutcome outcome, DateTime? completedAt, StepProgress progress
});




}
/// @nodoc
class __$RoutineLogCopyWithImpl<$Res>
    implements _$RoutineLogCopyWith<$Res> {
  __$RoutineLogCopyWithImpl(this._self, this._then);

  final _RoutineLog _self;
  final $Res Function(_RoutineLog) _then;

/// Create a copy of RoutineLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? routineId = null,Object? date = null,Object? outcome = null,Object? completedAt = freezed,Object? progress = null,}) {
  return _then(_RoutineLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LogicalDate,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as RoutineOutcome,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as StepProgress,
  ));
}


}

// dart format on
