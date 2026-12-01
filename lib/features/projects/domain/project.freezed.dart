// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Project {

 String get id; String get name; String get sortKey; DateTime get createdAt; DateTime get updatedAt; ProjectType get type; ProjectStatus get status; String? get description; String? get category;/// Index into the project palette.
 int? get color; String? get emoji;/// Only for pools.
 PoolPick? get poolPick; LogicalDate? get deadline; String? get targetUnit; double? get targetTotal; DateTime? get completedAt;
/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectCopyWith<Project> get copyWith => _$ProjectCopyWithImpl<Project>(this as Project, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Project;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Project&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sortKey, _this.sortKey) || other.sortKey == _this.sortKey)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.poolPick, _this.poolPick) || other.poolPick == _this.poolPick)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.targetUnit, _this.targetUnit) || other.targetUnit == _this.targetUnit)&&(identical(other.targetTotal, _this.targetTotal) || other.targetTotal == _this.targetTotal)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}


@override
int get hashCode {
  final _this = this as Project;
  return Object.hash(runtimeType,_this.id,_this.name,_this.sortKey,_this.createdAt,_this.updatedAt,_this.type,_this.status,_this.description,_this.category,_this.color,_this.emoji,_this.poolPick,_this.deadline,_this.targetUnit,_this.targetTotal,_this.completedAt);
}

@override
String toString() {
  final _this = this as Project;
  return 'Project(id: ${_this.id}, name: ${_this.name}, sortKey: ${_this.sortKey}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, type: ${_this.type}, status: ${_this.status}, description: ${_this.description}, category: ${_this.category}, color: ${_this.color}, emoji: ${_this.emoji}, poolPick: ${_this.poolPick}, deadline: ${_this.deadline}, targetUnit: ${_this.targetUnit}, targetTotal: ${_this.targetTotal}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $ProjectCopyWith<$Res>  {
  factory $ProjectCopyWith(Project value, $Res Function(Project) _then) = _$ProjectCopyWithImpl;
@useResult
$Res call({
 String id, String name, String sortKey, DateTime createdAt, DateTime updatedAt, ProjectType type, ProjectStatus status, String? description, String? category, int? color, String? emoji, PoolPick? poolPick, LogicalDate? deadline, String? targetUnit, double? targetTotal, DateTime? completedAt
});




}
/// @nodoc
class _$ProjectCopyWithImpl<$Res>
    implements $ProjectCopyWith<$Res> {
  _$ProjectCopyWithImpl(this._self, this._then);

  final Project _self;
  final $Res Function(Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? type = null,Object? status = null,Object? description = freezed,Object? category = freezed,Object? color = freezed,Object? emoji = freezed,Object? poolPick = freezed,Object? deadline = freezed,Object? targetUnit = freezed,Object? targetTotal = freezed,Object? completedAt = freezed,}) {
  return _then(Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProjectType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,poolPick: freezed == poolPick ? _self.poolPick : poolPick // ignore: cast_nullable_to_non_nullable
as PoolPick?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as LogicalDate?,targetUnit: freezed == targetUnit ? _self.targetUnit : targetUnit // ignore: cast_nullable_to_non_nullable
as String?,targetTotal: freezed == targetTotal ? _self.targetTotal : targetTotal // ignore: cast_nullable_to_non_nullable
as double?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Project].
extension ProjectPatterns on Project {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Project value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Project value)  $default,){
final _that = this;
switch (_that) {
case _Project():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Project value)?  $default,){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  ProjectType type,  ProjectStatus status,  String? description,  String? category,  int? color,  String? emoji,  PoolPick? poolPick,  LogicalDate? deadline,  String? targetUnit,  double? targetTotal,  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.name,_that.sortKey,_that.createdAt,_that.updatedAt,_that.type,_that.status,_that.description,_that.category,_that.color,_that.emoji,_that.poolPick,_that.deadline,_that.targetUnit,_that.targetTotal,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  ProjectType type,  ProjectStatus status,  String? description,  String? category,  int? color,  String? emoji,  PoolPick? poolPick,  LogicalDate? deadline,  String? targetUnit,  double? targetTotal,  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _Project():
return $default(_that.id,_that.name,_that.sortKey,_that.createdAt,_that.updatedAt,_that.type,_that.status,_that.description,_that.category,_that.color,_that.emoji,_that.poolPick,_that.deadline,_that.targetUnit,_that.targetTotal,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String sortKey,  DateTime createdAt,  DateTime updatedAt,  ProjectType type,  ProjectStatus status,  String? description,  String? category,  int? color,  String? emoji,  PoolPick? poolPick,  LogicalDate? deadline,  String? targetUnit,  double? targetTotal,  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.name,_that.sortKey,_that.createdAt,_that.updatedAt,_that.type,_that.status,_that.description,_that.category,_that.color,_that.emoji,_that.poolPick,_that.deadline,_that.targetUnit,_that.targetTotal,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Project extends Project {
  const _Project({required this.id, required this.name, required this.sortKey, required this.createdAt, required this.updatedAt, this.type = ProjectType.sequential, this.status = ProjectStatus.active, this.description, this.category, this.color, this.emoji, this.poolPick, this.deadline, this.targetUnit, this.targetTotal, this.completedAt}): super._();
  

@override final  String id;
@override final  String name;
@override final  String sortKey;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  ProjectType type;
@override@JsonKey() final  ProjectStatus status;
@override final  String? description;
@override final  String? category;
/// Index into the project palette.
@override final  int? color;
@override final  String? emoji;
/// Only for pools.
@override final  PoolPick? poolPick;
@override final  LogicalDate? deadline;
@override final  String? targetUnit;
@override final  double? targetTotal;
@override final  DateTime? completedAt;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectCopyWith<_Project> get copyWith => __$ProjectCopyWithImpl<_Project>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Project&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sortKey, sortKey) || other.sortKey == sortKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.color, color) || other.color == color)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.poolPick, poolPick) || other.poolPick == poolPick)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.targetUnit, targetUnit) || other.targetUnit == targetUnit)&&(identical(other.targetTotal, targetTotal) || other.targetTotal == targetTotal)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,sortKey,createdAt,updatedAt,type,status,description,category,color,emoji,poolPick,deadline,targetUnit,targetTotal,completedAt);
}

@override
String toString() {
    return 'Project(id: $id, name: $name, sortKey: $sortKey, createdAt: $createdAt, updatedAt: $updatedAt, type: $type, status: $status, description: $description, category: $category, color: $color, emoji: $emoji, poolPick: $poolPick, deadline: $deadline, targetUnit: $targetUnit, targetTotal: $targetTotal, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$ProjectCopyWith<$Res> implements $ProjectCopyWith<$Res> {
  factory _$ProjectCopyWith(_Project value, $Res Function(_Project) _then) = __$ProjectCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String sortKey, DateTime createdAt, DateTime updatedAt, ProjectType type, ProjectStatus status, String? description, String? category, int? color, String? emoji, PoolPick? poolPick, LogicalDate? deadline, String? targetUnit, double? targetTotal, DateTime? completedAt
});




}
/// @nodoc
class __$ProjectCopyWithImpl<$Res>
    implements _$ProjectCopyWith<$Res> {
  __$ProjectCopyWithImpl(this._self, this._then);

  final _Project _self;
  final $Res Function(_Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? sortKey = null,Object? createdAt = null,Object? updatedAt = null,Object? type = null,Object? status = null,Object? description = freezed,Object? category = freezed,Object? color = freezed,Object? emoji = freezed,Object? poolPick = freezed,Object? deadline = freezed,Object? targetUnit = freezed,Object? targetTotal = freezed,Object? completedAt = freezed,}) {
  return _then(_Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sortKey: null == sortKey ? _self.sortKey : sortKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProjectType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,poolPick: freezed == poolPick ? _self.poolPick : poolPick // ignore: cast_nullable_to_non_nullable
as PoolPick?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as LogicalDate?,targetUnit: freezed == targetUnit ? _self.targetUnit : targetUnit // ignore: cast_nullable_to_non_nullable
as String?,targetTotal: freezed == targetTotal ? _self.targetTotal : targetTotal // ignore: cast_nullable_to_non_nullable
as double?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
