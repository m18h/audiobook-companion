// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookProgress {

 int get currentMs;/// Monotonic — the spoiler gate reads this, never [currentMs].
 int get furthestMs;/// Last local play/update or server lastUpdate (ms epoch) — orders the
/// Continue carousel by recency.
 int get updatedAtMs;
/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookProgressCopyWith<BookProgress> get copyWith => _$BookProgressCopyWithImpl<BookProgress>(this as BookProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookProgress&&(identical(other.currentMs, _this.currentMs) || other.currentMs == _this.currentMs)&&(identical(other.furthestMs, _this.furthestMs) || other.furthestMs == _this.furthestMs)&&(identical(other.updatedAtMs, _this.updatedAtMs) || other.updatedAtMs == _this.updatedAtMs));
}


@override
int get hashCode {
  final _this = this as BookProgress;
  return Object.hash(runtimeType,_this.currentMs,_this.furthestMs,_this.updatedAtMs);
}

@override
String toString() {
  final _this = this as BookProgress;
  return 'BookProgress(currentMs: ${_this.currentMs}, furthestMs: ${_this.furthestMs}, updatedAtMs: ${_this.updatedAtMs})';
}


}

/// @nodoc
abstract mixin class $BookProgressCopyWith<$Res>  {
  factory $BookProgressCopyWith(BookProgress value, $Res Function(BookProgress) _then) = _$BookProgressCopyWithImpl;
@useResult
$Res call({
 int currentMs, int furthestMs, int updatedAtMs
});




}
/// @nodoc
class _$BookProgressCopyWithImpl<$Res>
    implements $BookProgressCopyWith<$Res> {
  _$BookProgressCopyWithImpl(this._self, this._then);

  final BookProgress _self;
  final $Res Function(BookProgress) _then;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentMs = null,Object? furthestMs = null,Object? updatedAtMs = null,}) {
  return _then(BookProgress(
currentMs: null == currentMs ? _self.currentMs : currentMs // ignore: cast_nullable_to_non_nullable
as int,furthestMs: null == furthestMs ? _self.furthestMs : furthestMs // ignore: cast_nullable_to_non_nullable
as int,updatedAtMs: null == updatedAtMs ? _self.updatedAtMs : updatedAtMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BookProgress].
extension BookProgressPatterns on BookProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookProgress value)  $default,){
final _that = this;
switch (_that) {
case _BookProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookProgress value)?  $default,){
final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentMs,  int furthestMs,  int updatedAtMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that.currentMs,_that.furthestMs,_that.updatedAtMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentMs,  int furthestMs,  int updatedAtMs)  $default,) {final _that = this;
switch (_that) {
case _BookProgress():
return $default(_that.currentMs,_that.furthestMs,_that.updatedAtMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentMs,  int furthestMs,  int updatedAtMs)?  $default,) {final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that.currentMs,_that.furthestMs,_that.updatedAtMs);case _:
  return null;

}
}

}

/// @nodoc


class _BookProgress implements BookProgress {
  const _BookProgress({this.currentMs = 0, this.furthestMs = 0, this.updatedAtMs = 0});
  

@override@JsonKey() final  int currentMs;
/// Monotonic — the spoiler gate reads this, never [currentMs].
@override@JsonKey() final  int furthestMs;
/// Last local play/update or server lastUpdate (ms epoch) — orders the
/// Continue carousel by recency.
@override@JsonKey() final  int updatedAtMs;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookProgressCopyWith<_BookProgress> get copyWith => __$BookProgressCopyWithImpl<_BookProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookProgress&&(identical(other.currentMs, currentMs) || other.currentMs == currentMs)&&(identical(other.furthestMs, furthestMs) || other.furthestMs == furthestMs)&&(identical(other.updatedAtMs, updatedAtMs) || other.updatedAtMs == updatedAtMs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currentMs,furthestMs,updatedAtMs);
}

@override
String toString() {
    return 'BookProgress(currentMs: $currentMs, furthestMs: $furthestMs, updatedAtMs: $updatedAtMs)';
}


}

/// @nodoc
abstract mixin class _$BookProgressCopyWith<$Res> implements $BookProgressCopyWith<$Res> {
  factory _$BookProgressCopyWith(_BookProgress value, $Res Function(_BookProgress) _then) = __$BookProgressCopyWithImpl;
@override @useResult
$Res call({
 int currentMs, int furthestMs, int updatedAtMs
});




}
/// @nodoc
class __$BookProgressCopyWithImpl<$Res>
    implements _$BookProgressCopyWith<$Res> {
  __$BookProgressCopyWithImpl(this._self, this._then);

  final _BookProgress _self;
  final $Res Function(_BookProgress) _then;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentMs = null,Object? furthestMs = null,Object? updatedAtMs = null,}) {
  return _then(_BookProgress(
currentMs: null == currentMs ? _self.currentMs : currentMs // ignore: cast_nullable_to_non_nullable
as int,furthestMs: null == furthestMs ? _self.furthestMs : furthestMs // ignore: cast_nullable_to_non_nullable
as int,updatedAtMs: null == updatedAtMs ? _self.updatedAtMs : updatedAtMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
