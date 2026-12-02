// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_step.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutineStep {

 String get id; String get routineId; String get title; String get sortKey; int? get durationSec; int get weekdayMask; int? get sets; int? get reps; double? get weight; int? get restSec;
/// Create a copy of RoutineStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineStepCopyWith<RoutineStep> get copyWith => _$RoutineStepCopyWithImpl<RoutineStep>(this as RoutineStep, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoutineStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineStep&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.routineId, _this.routineId) || other.routineId == _this.routineId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.sortKey, _this.sortKey) || other.sortKey == _this.sortKey)&&(identical(other.durationSec, _this.durationSec) || other.durationSec == _this.durationSec)&&(identical(other.weekdayMask, _this.weekdayMask) || other.weekdayMask == _this.weekdayMask)&&(identical(other.sets, _this.sets) || other.sets == _this.sets)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.restSec, _this.restSec) || other.restSec == _this.restSec));
}


@override
int get hashCode {
  final _this = this as RoutineStep;
  return Object.hash(runtimeType,_this.id,_this.routineId,_this.title,_this.sortKey,_this.durationSec,_this.weekdayMask,_this.sets,_this.reps,_this.weight,_this.restSec);
}

@override
String toString() {
  final _this = this as RoutineStep;
  return 'RoutineStep(id: ${_this.id}, routineId: ${_this.routineId}, title: ${_this.title}, sortKey: ${_this.sortKey}, durationSec: ${_this.durationSec}, weekdayMask: ${_this.weekdayMask}, sets: ${_this.sets}, reps: ${_this.reps}, weight: ${_this.weight}, restSec: ${_this.restSec})';
}


}

/// @nodoc
abstract mixin class $RoutineStepCopyWith<$Res>  {
  factory $RoutineStepCopyWith(RoutineStep value, $Res Function(RoutineStep) _then) = _$RoutineStepCopyWithImpl;
@useResult
$Res call({
 String id, String routineId, String title, String sortKey, int? durationSec, int weekdayMask, int? sets, int? reps, double? weight, int? restSec
});




}
/// @nodoc
class _$RoutineStepCopyWithImpl<$Res>
    implements $RoutineStepCopyWith<$Res> {
  _$RoutineStepCopyWithImpl(this._self, this._then);

  final RoutineStep _self;
  final $Res Function(RoutineStep) _then;

/// Create a copy of RoutineStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? routineId = null,Object? title = null,Object? sortKey = null,Object? durationSec = freezed,Object? weekdayMask = null,Object? sets = freezed,Object? reps = freezed,Object? weight = freezed,Object? restSec = freezed,}) {
  return _then(RoutineStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,durationSec: freezed == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int?,weekdayMask: null == weekdayMask ? _self.weekdayMask : weekdayMask // ignore: cast_nullable_to_non_nullable
as int,sets: freezed == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,restSec: freezed == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutineStep].
extension RoutineStepPatterns on RoutineStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutineStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutineStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutineStep value)  $default,){
final _that = this;
switch (_that) {
case _RoutineStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutineStep value)?  $default,){
final _that = this;
switch (_that) {
case _RoutineStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String routineId,  String title,  String sortKey,  int? durationSec,  int weekdayMask,  int? sets,  int? reps,  double? weight,  int? restSec)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutineStep() when $default != null:
return $default(_that.id,_that.routineId,_that.title,_that.sortKey,_that.durationSec,_that.weekdayMask,_that.sets,_that.reps,_that.weight,_that.restSec);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String routineId,  String title,  String sortKey,  int? durationSec,  int weekdayMask,  int? sets,  int? reps,  double? weight,  int? restSec)  $default,) {final _that = this;
switch (_that) {
case _RoutineStep():
return $default(_that.id,_that.routineId,_that.title,_that.sortKey,_that.durationSec,_that.weekdayMask,_that.sets,_that.reps,_that.weight,_that.restSec);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String routineId,  String title,  String sortKey,  int? durationSec,  int weekdayMask,  int? sets,  int? reps,  double? weight,  int? restSec)?  $default,) {final _that = this;
switch (_that) {
case _RoutineStep() when $default != null:
return $default(_that.id,_that.routineId,_that.title,_that.sortKey,_that.durationSec,_that.weekdayMask,_that.sets,_that.reps,_that.weight,_that.restSec);case _:
  return null;

}
}

}

/// @nodoc


class _RoutineStep extends RoutineStep {
  const _RoutineStep({required this.id, required this.routineId, required this.title, required this.sortKey, this.durationSec, this.weekdayMask = allWeekdaysMask, this.sets, this.reps, this.weight, this.restSec}): super._();
  

@override final  String id;
@override final  String routineId;
@override final  String title;
@override final  String sortKey;
@override final  int? durationSec;
@override@JsonKey() final  int weekdayMask;
@override final  int? sets;
@override final  int? reps;
@override final  double? weight;
@override final  int? restSec;

/// Create a copy of RoutineStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutineStepCopyWith<_RoutineStep> get copyWith => __$RoutineStepCopyWithImpl<_RoutineStep>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutineStep&&(identical(other.id, id) || other.id == id)&&(identical(other.routineId, routineId) || other.routineId == routineId)&&(identical(other.title, title) || other.title == title)&&(identical(other.sortKey, sortKey) || other.sortKey == sortKey)&&(identical(other.durationSec, durationSec) || other.durationSec == durationSec)&&(identical(other.weekdayMask, weekdayMask) || other.weekdayMask == weekdayMask)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.restSec, restSec) || other.restSec == restSec));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,routineId,title,sortKey,durationSec,weekdayMask,sets,reps,weight,restSec);
}

@override
String toString() {
    return 'RoutineStep(id: $id, routineId: $routineId, title: $title, sortKey: $sortKey, durationSec: $durationSec, weekdayMask: $weekdayMask, sets: $sets, reps: $reps, weight: $weight, restSec: $restSec)';
}


}

/// @nodoc
abstract mixin class _$RoutineStepCopyWith<$Res> implements $RoutineStepCopyWith<$Res> {
  factory _$RoutineStepCopyWith(_RoutineStep value, $Res Function(_RoutineStep) _then) = __$RoutineStepCopyWithImpl;
@override @useResult
$Res call({
 String id, String routineId, String title, String sortKey, int? durationSec, int weekdayMask, int? sets, int? reps, double? weight, int? restSec
});




}
/// @nodoc
class __$RoutineStepCopyWithImpl<$Res>
    implements _$RoutineStepCopyWith<$Res> {
  __$RoutineStepCopyWithImpl(this._self, this._then);

  final _RoutineStep _self;
  final $Res Function(_RoutineStep) _then;

/// Create a copy of RoutineStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? routineId = null,Object? title = null,Object? sortKey = null,Object? durationSec = freezed,Object? weekdayMask = null,Object? sets = freezed,Object? reps = freezed,Object? weight = freezed,Object? restSec = freezed,}) {
  return _then(_RoutineStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,durationSec: freezed == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int?,weekdayMask: null == weekdayMask ? _self.weekdayMask : weekdayMask // ignore: cast_nullable_to_non_nullable
as int,sets: freezed == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,restSec: freezed == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
