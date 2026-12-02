// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_set_log.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutSetLog {

 String get id; String get routineId; String get stepId; LogicalDate get date; int get setIndex; int get reps; DateTime get doneAt; double? get weight;
/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSetLogCopyWith<WorkoutSetLog> get copyWith => _$WorkoutSetLogCopyWithImpl<WorkoutSetLog>(this as WorkoutSetLog, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutSetLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSetLog&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.routineId, _this.routineId) || other.routineId == _this.routineId)&&(identical(other.stepId, _this.stepId) || other.stepId == _this.stepId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.setIndex, _this.setIndex) || other.setIndex == _this.setIndex)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.doneAt, _this.doneAt) || other.doneAt == _this.doneAt)&&(identical(other.weight, _this.weight) || other.weight == _this.weight));
}


@override
int get hashCode {
  final _this = this as WorkoutSetLog;
  return Object.hash(runtimeType,_this.id,_this.routineId,_this.stepId,_this.date,_this.setIndex,_this.reps,_this.doneAt,_this.weight);
}

@override
String toString() {
  final _this = this as WorkoutSetLog;
  return 'WorkoutSetLog(id: ${_this.id}, routineId: ${_this.routineId}, stepId: ${_this.stepId}, date: ${_this.date}, setIndex: ${_this.setIndex}, reps: ${_this.reps}, doneAt: ${_this.doneAt}, weight: ${_this.weight})';
}


}

/// @nodoc
abstract mixin class $WorkoutSetLogCopyWith<$Res>  {
  factory $WorkoutSetLogCopyWith(WorkoutSetLog value, $Res Function(WorkoutSetLog) _then) = _$WorkoutSetLogCopyWithImpl;
@useResult
$Res call({
 String id, String routineId, String stepId, LogicalDate date, int setIndex, int reps, DateTime doneAt, double? weight
});




}
/// @nodoc
class _$WorkoutSetLogCopyWithImpl<$Res>
    implements $WorkoutSetLogCopyWith<$Res> {
  _$WorkoutSetLogCopyWithImpl(this._self, this._then);

  final WorkoutSetLog _self;
  final $Res Function(WorkoutSetLog) _then;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? routineId = null,Object? stepId = null,Object? date = null,Object? setIndex = null,Object? reps = null,Object? doneAt = null,Object? weight = freezed,}) {
  return _then(WorkoutSetLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,stepId: null == stepId ? _self.stepId : stepId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LogicalDate,setIndex: null == setIndex ? _self.setIndex : setIndex // ignore: cast_nullable_to_non_nullable
as int,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,doneAt: null == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSetLog].
extension WorkoutSetLogPatterns on WorkoutSetLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSetLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSetLog value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSetLog value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String routineId,  String stepId,  LogicalDate date,  int setIndex,  int reps,  DateTime doneAt,  double? weight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
return $default(_that.id,_that.routineId,_that.stepId,_that.date,_that.setIndex,_that.reps,_that.doneAt,_that.weight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String routineId,  String stepId,  LogicalDate date,  int setIndex,  int reps,  DateTime doneAt,  double? weight)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetLog():
return $default(_that.id,_that.routineId,_that.stepId,_that.date,_that.setIndex,_that.reps,_that.doneAt,_that.weight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String routineId,  String stepId,  LogicalDate date,  int setIndex,  int reps,  DateTime doneAt,  double? weight)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
return $default(_that.id,_that.routineId,_that.stepId,_that.date,_that.setIndex,_that.reps,_that.doneAt,_that.weight);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSetLog implements WorkoutSetLog {
  const _WorkoutSetLog({required this.id, required this.routineId, required this.stepId, required this.date, required this.setIndex, required this.reps, required this.doneAt, this.weight});
  

@override final  String id;
@override final  String routineId;
@override final  String stepId;
@override final  LogicalDate date;
@override final  int setIndex;
@override final  int reps;
@override final  DateTime doneAt;
@override final  double? weight;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSetLogCopyWith<_WorkoutSetLog> get copyWith => __$WorkoutSetLogCopyWithImpl<_WorkoutSetLog>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSetLog&&(identical(other.id, id) || other.id == id)&&(identical(other.routineId, routineId) || other.routineId == routineId)&&(identical(other.stepId, stepId) || other.stepId == stepId)&&(identical(other.date, date) || other.date == date)&&(identical(other.setIndex, setIndex) || other.setIndex == setIndex)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.doneAt, doneAt) || other.doneAt == doneAt)&&(identical(other.weight, weight) || other.weight == weight));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,routineId,stepId,date,setIndex,reps,doneAt,weight);
}

@override
String toString() {
    return 'WorkoutSetLog(id: $id, routineId: $routineId, stepId: $stepId, date: $date, setIndex: $setIndex, reps: $reps, doneAt: $doneAt, weight: $weight)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSetLogCopyWith<$Res> implements $WorkoutSetLogCopyWith<$Res> {
  factory _$WorkoutSetLogCopyWith(_WorkoutSetLog value, $Res Function(_WorkoutSetLog) _then) = __$WorkoutSetLogCopyWithImpl;
@override @useResult
$Res call({
 String id, String routineId, String stepId, LogicalDate date, int setIndex, int reps, DateTime doneAt, double? weight
});




}
/// @nodoc
class __$WorkoutSetLogCopyWithImpl<$Res>
    implements _$WorkoutSetLogCopyWith<$Res> {
  __$WorkoutSetLogCopyWithImpl(this._self, this._then);

  final _WorkoutSetLog _self;
  final $Res Function(_WorkoutSetLog) _then;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? routineId = null,Object? stepId = null,Object? date = null,Object? setIndex = null,Object? reps = null,Object? doneAt = null,Object? weight = freezed,}) {
  return _then(_WorkoutSetLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,stepId: null == stepId ? _self.stepId : stepId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LogicalDate,setIndex: null == setIndex ? _self.setIndex : setIndex // ignore: cast_nullable_to_non_nullable
as int,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,doneAt: null == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
