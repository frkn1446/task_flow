// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_pause.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutinePause {

 String get id; LogicalDate get startDate; LogicalDate get endDate; String? get routineId; String? get note;
/// Create a copy of RoutinePause
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutinePauseCopyWith<RoutinePause> get copyWith => _$RoutinePauseCopyWithImpl<RoutinePause>(this as RoutinePause, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoutinePause;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutinePause&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.routineId, _this.routineId) || other.routineId == _this.routineId)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as RoutinePause;
  return Object.hash(runtimeType,_this.id,_this.startDate,_this.endDate,_this.routineId,_this.note);
}

@override
String toString() {
  final _this = this as RoutinePause;
  return 'RoutinePause(id: ${_this.id}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, routineId: ${_this.routineId}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $RoutinePauseCopyWith<$Res>  {
  factory $RoutinePauseCopyWith(RoutinePause value, $Res Function(RoutinePause) _then) = _$RoutinePauseCopyWithImpl;
@useResult
$Res call({
 String id, LogicalDate startDate, LogicalDate endDate, String? routineId, String? note
});




}
/// @nodoc
class _$RoutinePauseCopyWithImpl<$Res>
    implements $RoutinePauseCopyWith<$Res> {
  _$RoutinePauseCopyWithImpl(this._self, this._then);

  final RoutinePause _self;
  final $Res Function(RoutinePause) _then;

/// Create a copy of RoutinePause
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startDate = null,Object? endDate = null,Object? routineId = freezed,Object? note = freezed,}) {
  return _then(RoutinePause(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,routineId: freezed == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutinePause].
extension RoutinePausePatterns on RoutinePause {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutinePause value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutinePause() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutinePause value)  $default,){
final _that = this;
switch (_that) {
case _RoutinePause():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutinePause value)?  $default,){
final _that = this;
switch (_that) {
case _RoutinePause() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LogicalDate startDate,  LogicalDate endDate,  String? routineId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutinePause() when $default != null:
return $default(_that.id,_that.startDate,_that.endDate,_that.routineId,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LogicalDate startDate,  LogicalDate endDate,  String? routineId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _RoutinePause():
return $default(_that.id,_that.startDate,_that.endDate,_that.routineId,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LogicalDate startDate,  LogicalDate endDate,  String? routineId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _RoutinePause() when $default != null:
return $default(_that.id,_that.startDate,_that.endDate,_that.routineId,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _RoutinePause extends RoutinePause {
  const _RoutinePause({required this.id, required this.startDate, required this.endDate, this.routineId, this.note}): super._();
  

@override final  String id;
@override final  LogicalDate startDate;
@override final  LogicalDate endDate;
@override final  String? routineId;
@override final  String? note;

/// Create a copy of RoutinePause
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutinePauseCopyWith<_RoutinePause> get copyWith => __$RoutinePauseCopyWithImpl<_RoutinePause>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutinePause&&(identical(other.id, id) || other.id == id)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.routineId, routineId) || other.routineId == routineId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,startDate,endDate,routineId,note);
}

@override
String toString() {
    return 'RoutinePause(id: $id, startDate: $startDate, endDate: $endDate, routineId: $routineId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RoutinePauseCopyWith<$Res> implements $RoutinePauseCopyWith<$Res> {
  factory _$RoutinePauseCopyWith(_RoutinePause value, $Res Function(_RoutinePause) _then) = __$RoutinePauseCopyWithImpl;
@override @useResult
$Res call({
 String id, LogicalDate startDate, LogicalDate endDate, String? routineId, String? note
});




}
/// @nodoc
class __$RoutinePauseCopyWithImpl<$Res>
    implements _$RoutinePauseCopyWith<$Res> {
  __$RoutinePauseCopyWithImpl(this._self, this._then);

  final _RoutinePause _self;
  final $Res Function(_RoutinePause) _then;

/// Create a copy of RoutinePause
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startDate = null,Object? endDate = null,Object? routineId = freezed,Object? note = freezed,}) {
  return _then(_RoutinePause(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as LogicalDate,routineId: freezed == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
