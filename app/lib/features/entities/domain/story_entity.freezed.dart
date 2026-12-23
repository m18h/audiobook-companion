// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EntityVersion {

 int get asOfChapter; String get descriptor; String get description;
/// Create a copy of EntityVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntityVersionCopyWith<EntityVersion> get copyWith => _$EntityVersionCopyWithImpl<EntityVersion>(this as EntityVersion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntityVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntityVersion&&(identical(other.asOfChapter, _this.asOfChapter) || other.asOfChapter == _this.asOfChapter)&&(identical(other.descriptor, _this.descriptor) || other.descriptor == _this.descriptor)&&(identical(other.description, _this.description) || other.description == _this.description));
}


@override
int get hashCode {
  final _this = this as EntityVersion;
  return Object.hash(runtimeType,_this.asOfChapter,_this.descriptor,_this.description);
}

@override
String toString() {
  final _this = this as EntityVersion;
  return 'EntityVersion(asOfChapter: ${_this.asOfChapter}, descriptor: ${_this.descriptor}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $EntityVersionCopyWith<$Res>  {
  factory $EntityVersionCopyWith(EntityVersion value, $Res Function(EntityVersion) _then) = _$EntityVersionCopyWithImpl;
@useResult
$Res call({
 int asOfChapter, String descriptor, String description
});




}
/// @nodoc
class _$EntityVersionCopyWithImpl<$Res>
    implements $EntityVersionCopyWith<$Res> {
  _$EntityVersionCopyWithImpl(this._self, this._then);

  final EntityVersion _self;
  final $Res Function(EntityVersion) _then;

/// Create a copy of EntityVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asOfChapter = null,Object? descriptor = null,Object? description = null,}) {
  return _then(EntityVersion(
asOfChapter: null == asOfChapter ? _self.asOfChapter : asOfChapter // ignore: cast_nullable_to_non_nullable
as int,descriptor: null == descriptor ? _self.descriptor : descriptor // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EntityVersion].
extension EntityVersionPatterns on EntityVersion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntityVersion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntityVersion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntityVersion value)  $default,){
final _that = this;
switch (_that) {
case _EntityVersion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntityVersion value)?  $default,){
final _that = this;
switch (_that) {
case _EntityVersion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int asOfChapter,  String descriptor,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntityVersion() when $default != null:
return $default(_that.asOfChapter,_that.descriptor,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int asOfChapter,  String descriptor,  String description)  $default,) {final _that = this;
switch (_that) {
case _EntityVersion():
return $default(_that.asOfChapter,_that.descriptor,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int asOfChapter,  String descriptor,  String description)?  $default,) {final _that = this;
switch (_that) {
case _EntityVersion() when $default != null:
return $default(_that.asOfChapter,_that.descriptor,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _EntityVersion implements EntityVersion {
  const _EntityVersion({required this.asOfChapter, required this.descriptor, required this.description});
  

@override final  int asOfChapter;
@override final  String descriptor;
@override final  String description;

/// Create a copy of EntityVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntityVersionCopyWith<_EntityVersion> get copyWith => __$EntityVersionCopyWithImpl<_EntityVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntityVersion&&(identical(other.asOfChapter, asOfChapter) || other.asOfChapter == asOfChapter)&&(identical(other.descriptor, descriptor) || other.descriptor == descriptor)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode {
    return Object.hash(runtimeType,asOfChapter,descriptor,description);
}

@override
String toString() {
    return 'EntityVersion(asOfChapter: $asOfChapter, descriptor: $descriptor, description: $description)';
}


}

/// @nodoc
abstract mixin class _$EntityVersionCopyWith<$Res> implements $EntityVersionCopyWith<$Res> {
  factory _$EntityVersionCopyWith(_EntityVersion value, $Res Function(_EntityVersion) _then) = __$EntityVersionCopyWithImpl;
@override @useResult
$Res call({
 int asOfChapter, String descriptor, String description
});




}
/// @nodoc
class __$EntityVersionCopyWithImpl<$Res>
    implements _$EntityVersionCopyWith<$Res> {
  __$EntityVersionCopyWithImpl(this._self, this._then);

  final _EntityVersion _self;
  final $Res Function(_EntityVersion) _then;

/// Create a copy of EntityVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asOfChapter = null,Object? descriptor = null,Object? description = null,}) {
  return _then(_EntityVersion(
asOfChapter: null == asOfChapter ? _self.asOfChapter : asOfChapter // ignore: cast_nullable_to_non_nullable
as int,descriptor: null == descriptor ? _self.descriptor : descriptor // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$StoryEntity {

 String get id; String get bookId; EntityKind get kind; String get name; String get role; int get firstHeardMs; int get firstChapterIdx; List<int> get chapterIdxs; List<EntityVersion> get versions;
/// Create a copy of StoryEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoryEntityCopyWith<StoryEntity> get copyWith => _$StoryEntityCopyWithImpl<StoryEntity>(this as StoryEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StoryEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoryEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.firstHeardMs, _this.firstHeardMs) || other.firstHeardMs == _this.firstHeardMs)&&(identical(other.firstChapterIdx, _this.firstChapterIdx) || other.firstChapterIdx == _this.firstChapterIdx)&&const DeepCollectionEquality().equals(other.chapterIdxs, _this.chapterIdxs)&&const DeepCollectionEquality().equals(other.versions, _this.versions));
}


@override
int get hashCode {
  final _this = this as StoryEntity;
  return Object.hash(runtimeType,_this.id,_this.bookId,_this.kind,_this.name,_this.role,_this.firstHeardMs,_this.firstChapterIdx,const DeepCollectionEquality().hash(_this.chapterIdxs),const DeepCollectionEquality().hash(_this.versions));
}

@override
String toString() {
  final _this = this as StoryEntity;
  return 'StoryEntity(id: ${_this.id}, bookId: ${_this.bookId}, kind: ${_this.kind}, name: ${_this.name}, role: ${_this.role}, firstHeardMs: ${_this.firstHeardMs}, firstChapterIdx: ${_this.firstChapterIdx}, chapterIdxs: ${_this.chapterIdxs}, versions: ${_this.versions})';
}


}

/// @nodoc
abstract mixin class $StoryEntityCopyWith<$Res>  {
  factory $StoryEntityCopyWith(StoryEntity value, $Res Function(StoryEntity) _then) = _$StoryEntityCopyWithImpl;
@useResult
$Res call({
 String id, String bookId, EntityKind kind, String name, String role, int firstHeardMs, int firstChapterIdx, List<int> chapterIdxs, List<EntityVersion> versions
});




}
/// @nodoc
class _$StoryEntityCopyWithImpl<$Res>
    implements $StoryEntityCopyWith<$Res> {
  _$StoryEntityCopyWithImpl(this._self, this._then);

  final StoryEntity _self;
  final $Res Function(StoryEntity) _then;

/// Create a copy of StoryEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? kind = null,Object? name = null,Object? role = null,Object? firstHeardMs = null,Object? firstChapterIdx = null,Object? chapterIdxs = null,Object? versions = null,}) {
  return _then(StoryEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EntityKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstHeardMs: null == firstHeardMs ? _self.firstHeardMs : firstHeardMs // ignore: cast_nullable_to_non_nullable
as int,firstChapterIdx: null == firstChapterIdx ? _self.firstChapterIdx : firstChapterIdx // ignore: cast_nullable_to_non_nullable
as int,chapterIdxs: null == chapterIdxs ? _self.chapterIdxs : chapterIdxs // ignore: cast_nullable_to_non_nullable
as List<int>,versions: null == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as List<EntityVersion>,
  ));
}

}


/// Adds pattern-matching-related methods to [StoryEntity].
extension StoryEntityPatterns on StoryEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoryEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoryEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoryEntity value)  $default,){
final _that = this;
switch (_that) {
case _StoryEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoryEntity value)?  $default,){
final _that = this;
switch (_that) {
case _StoryEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookId,  EntityKind kind,  String name,  String role,  int firstHeardMs,  int firstChapterIdx,  List<int> chapterIdxs,  List<EntityVersion> versions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoryEntity() when $default != null:
return $default(_that.id,_that.bookId,_that.kind,_that.name,_that.role,_that.firstHeardMs,_that.firstChapterIdx,_that.chapterIdxs,_that.versions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookId,  EntityKind kind,  String name,  String role,  int firstHeardMs,  int firstChapterIdx,  List<int> chapterIdxs,  List<EntityVersion> versions)  $default,) {final _that = this;
switch (_that) {
case _StoryEntity():
return $default(_that.id,_that.bookId,_that.kind,_that.name,_that.role,_that.firstHeardMs,_that.firstChapterIdx,_that.chapterIdxs,_that.versions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookId,  EntityKind kind,  String name,  String role,  int firstHeardMs,  int firstChapterIdx,  List<int> chapterIdxs,  List<EntityVersion> versions)?  $default,) {final _that = this;
switch (_that) {
case _StoryEntity() when $default != null:
return $default(_that.id,_that.bookId,_that.kind,_that.name,_that.role,_that.firstHeardMs,_that.firstChapterIdx,_that.chapterIdxs,_that.versions);case _:
  return null;

}
}

}

/// @nodoc


class _StoryEntity extends StoryEntity {
  const _StoryEntity({required this.id, required this.bookId, required this.kind, required this.name, required this.role, required this.firstHeardMs, required this.firstChapterIdx, required  List<int> chapterIdxs, required  List<EntityVersion> versions}): _chapterIdxs = chapterIdxs,_versions = versions,super._();
  

@override final  String id;
@override final  String bookId;
@override final  EntityKind kind;
@override final  String name;
@override final  String role;
@override final  int firstHeardMs;
@override final  int firstChapterIdx;
 final  List<int> _chapterIdxs;
@override List<int> get chapterIdxs {
  if (_chapterIdxs is EqualUnmodifiableListView) return _chapterIdxs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chapterIdxs);
}

 final  List<EntityVersion> _versions;
@override List<EntityVersion> get versions {
  if (_versions is EqualUnmodifiableListView) return _versions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_versions);
}


/// Create a copy of StoryEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoryEntityCopyWith<_StoryEntity> get copyWith => __$StoryEntityCopyWithImpl<_StoryEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoryEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstHeardMs, firstHeardMs) || other.firstHeardMs == firstHeardMs)&&(identical(other.firstChapterIdx, firstChapterIdx) || other.firstChapterIdx == firstChapterIdx)&&const DeepCollectionEquality().equals(other.chapterIdxs, _chapterIdxs)&&const DeepCollectionEquality().equals(other.versions, _versions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,bookId,kind,name,role,firstHeardMs,firstChapterIdx,const DeepCollectionEquality().hash(_chapterIdxs),const DeepCollectionEquality().hash(_versions));
}

@override
String toString() {
    return 'StoryEntity(id: $id, bookId: $bookId, kind: $kind, name: $name, role: $role, firstHeardMs: $firstHeardMs, firstChapterIdx: $firstChapterIdx, chapterIdxs: $chapterIdxs, versions: $versions)';
}


}

/// @nodoc
abstract mixin class _$StoryEntityCopyWith<$Res> implements $StoryEntityCopyWith<$Res> {
  factory _$StoryEntityCopyWith(_StoryEntity value, $Res Function(_StoryEntity) _then) = __$StoryEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookId, EntityKind kind, String name, String role, int firstHeardMs, int firstChapterIdx, List<int> chapterIdxs, List<EntityVersion> versions
});




}
/// @nodoc
class __$StoryEntityCopyWithImpl<$Res>
    implements _$StoryEntityCopyWith<$Res> {
  __$StoryEntityCopyWithImpl(this._self, this._then);

  final _StoryEntity _self;
  final $Res Function(_StoryEntity) _then;

/// Create a copy of StoryEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? kind = null,Object? name = null,Object? role = null,Object? firstHeardMs = null,Object? firstChapterIdx = null,Object? chapterIdxs = null,Object? versions = null,}) {
  return _then(_StoryEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EntityKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstHeardMs: null == firstHeardMs ? _self.firstHeardMs : firstHeardMs // ignore: cast_nullable_to_non_nullable
as int,firstChapterIdx: null == firstChapterIdx ? _self.firstChapterIdx : firstChapterIdx // ignore: cast_nullable_to_non_nullable
as int,chapterIdxs: null == chapterIdxs ? _self._chapterIdxs : chapterIdxs // ignore: cast_nullable_to_non_nullable
as List<int>,versions: null == versions ? _self._versions : versions // ignore: cast_nullable_to_non_nullable
as List<EntityVersion>,
  ));
}


}

// dart format on
