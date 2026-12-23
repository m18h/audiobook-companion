// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pipeline_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PipelineStage {

 String get label; StageState get state; String get note;
/// Create a copy of PipelineStage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PipelineStageCopyWith<PipelineStage> get copyWith => _$PipelineStageCopyWithImpl<PipelineStage>(this as PipelineStage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PipelineStage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PipelineStage&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as PipelineStage;
  return Object.hash(runtimeType,_this.label,_this.state,_this.note);
}

@override
String toString() {
  final _this = this as PipelineStage;
  return 'PipelineStage(label: ${_this.label}, state: ${_this.state}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $PipelineStageCopyWith<$Res>  {
  factory $PipelineStageCopyWith(PipelineStage value, $Res Function(PipelineStage) _then) = _$PipelineStageCopyWithImpl;
@useResult
$Res call({
 String label, StageState state, String note
});




}
/// @nodoc
class _$PipelineStageCopyWithImpl<$Res>
    implements $PipelineStageCopyWith<$Res> {
  _$PipelineStageCopyWithImpl(this._self, this._then);

  final PipelineStage _self;
  final $Res Function(PipelineStage) _then;

/// Create a copy of PipelineStage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? state = null,Object? note = null,}) {
  return _then(PipelineStage(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as StageState,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PipelineStage].
extension PipelineStagePatterns on PipelineStage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PipelineStage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PipelineStage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PipelineStage value)  $default,){
final _that = this;
switch (_that) {
case _PipelineStage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PipelineStage value)?  $default,){
final _that = this;
switch (_that) {
case _PipelineStage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  StageState state,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PipelineStage() when $default != null:
return $default(_that.label,_that.state,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  StageState state,  String note)  $default,) {final _that = this;
switch (_that) {
case _PipelineStage():
return $default(_that.label,_that.state,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  StageState state,  String note)?  $default,) {final _that = this;
switch (_that) {
case _PipelineStage() when $default != null:
return $default(_that.label,_that.state,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _PipelineStage implements PipelineStage {
  const _PipelineStage({required this.label, required this.state, required this.note});
  

@override final  String label;
@override final  StageState state;
@override final  String note;

/// Create a copy of PipelineStage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PipelineStageCopyWith<_PipelineStage> get copyWith => __$PipelineStageCopyWithImpl<_PipelineStage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PipelineStage&&(identical(other.label, label) || other.label == label)&&(identical(other.state, state) || other.state == state)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,state,note);
}

@override
String toString() {
    return 'PipelineStage(label: $label, state: $state, note: $note)';
}


}

/// @nodoc
abstract mixin class _$PipelineStageCopyWith<$Res> implements $PipelineStageCopyWith<$Res> {
  factory _$PipelineStageCopyWith(_PipelineStage value, $Res Function(_PipelineStage) _then) = __$PipelineStageCopyWithImpl;
@override @useResult
$Res call({
 String label, StageState state, String note
});




}
/// @nodoc
class __$PipelineStageCopyWithImpl<$Res>
    implements _$PipelineStageCopyWith<$Res> {
  __$PipelineStageCopyWithImpl(this._self, this._then);

  final _PipelineStage _self;
  final $Res Function(_PipelineStage) _then;

/// Create a copy of PipelineStage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? state = null,Object? note = null,}) {
  return _then(_PipelineStage(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as StageState,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$BookPipeline {

 String get bookId;/// 0..100 overall.
 double get progress; List<PipelineStage> get stages; String get statusLine;
/// Create a copy of BookPipeline
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookPipelineCopyWith<BookPipeline> get copyWith => _$BookPipelineCopyWithImpl<BookPipeline>(this as BookPipeline, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookPipeline;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookPipeline&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&const DeepCollectionEquality().equals(other.stages, _this.stages)&&(identical(other.statusLine, _this.statusLine) || other.statusLine == _this.statusLine));
}


@override
int get hashCode {
  final _this = this as BookPipeline;
  return Object.hash(runtimeType,_this.bookId,_this.progress,const DeepCollectionEquality().hash(_this.stages),_this.statusLine);
}

@override
String toString() {
  final _this = this as BookPipeline;
  return 'BookPipeline(bookId: ${_this.bookId}, progress: ${_this.progress}, stages: ${_this.stages}, statusLine: ${_this.statusLine})';
}


}

/// @nodoc
abstract mixin class $BookPipelineCopyWith<$Res>  {
  factory $BookPipelineCopyWith(BookPipeline value, $Res Function(BookPipeline) _then) = _$BookPipelineCopyWithImpl;
@useResult
$Res call({
 String bookId, double progress, List<PipelineStage> stages, String statusLine
});




}
/// @nodoc
class _$BookPipelineCopyWithImpl<$Res>
    implements $BookPipelineCopyWith<$Res> {
  _$BookPipelineCopyWithImpl(this._self, this._then);

  final BookPipeline _self;
  final $Res Function(BookPipeline) _then;

/// Create a copy of BookPipeline
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? progress = null,Object? stages = null,Object? statusLine = null,}) {
  return _then(BookPipeline(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<PipelineStage>,statusLine: null == statusLine ? _self.statusLine : statusLine // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BookPipeline].
extension BookPipelinePatterns on BookPipeline {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookPipeline value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookPipeline() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookPipeline value)  $default,){
final _that = this;
switch (_that) {
case _BookPipeline():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookPipeline value)?  $default,){
final _that = this;
switch (_that) {
case _BookPipeline() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  double progress,  List<PipelineStage> stages,  String statusLine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookPipeline() when $default != null:
return $default(_that.bookId,_that.progress,_that.stages,_that.statusLine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  double progress,  List<PipelineStage> stages,  String statusLine)  $default,) {final _that = this;
switch (_that) {
case _BookPipeline():
return $default(_that.bookId,_that.progress,_that.stages,_that.statusLine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  double progress,  List<PipelineStage> stages,  String statusLine)?  $default,) {final _that = this;
switch (_that) {
case _BookPipeline() when $default != null:
return $default(_that.bookId,_that.progress,_that.stages,_that.statusLine);case _:
  return null;

}
}

}

/// @nodoc


class _BookPipeline implements BookPipeline {
  const _BookPipeline({required this.bookId, required this.progress, required  List<PipelineStage> stages, required this.statusLine}): _stages = stages;
  

@override final  String bookId;
/// 0..100 overall.
@override final  double progress;
 final  List<PipelineStage> _stages;
@override List<PipelineStage> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}

@override final  String statusLine;

/// Create a copy of BookPipeline
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookPipelineCopyWith<_BookPipeline> get copyWith => __$BookPipelineCopyWithImpl<_BookPipeline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookPipeline&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.progress, progress) || other.progress == progress)&&const DeepCollectionEquality().equals(other.stages, _stages)&&(identical(other.statusLine, statusLine) || other.statusLine == statusLine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,progress,const DeepCollectionEquality().hash(_stages),statusLine);
}

@override
String toString() {
    return 'BookPipeline(bookId: $bookId, progress: $progress, stages: $stages, statusLine: $statusLine)';
}


}

/// @nodoc
abstract mixin class _$BookPipelineCopyWith<$Res> implements $BookPipelineCopyWith<$Res> {
  factory _$BookPipelineCopyWith(_BookPipeline value, $Res Function(_BookPipeline) _then) = __$BookPipelineCopyWithImpl;
@override @useResult
$Res call({
 String bookId, double progress, List<PipelineStage> stages, String statusLine
});




}
/// @nodoc
class __$BookPipelineCopyWithImpl<$Res>
    implements _$BookPipelineCopyWith<$Res> {
  __$BookPipelineCopyWithImpl(this._self, this._then);

  final _BookPipeline _self;
  final $Res Function(_BookPipeline) _then;

/// Create a copy of BookPipeline
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? progress = null,Object? stages = null,Object? statusLine = null,}) {
  return _then(_BookPipeline(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<PipelineStage>,statusLine: null == statusLine ? _self.statusLine : statusLine // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PipelineQueueState {

 BookPipeline? get current; List<String> get upNextBookIds; bool get paused;
/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PipelineQueueStateCopyWith<PipelineQueueState> get copyWith => _$PipelineQueueStateCopyWithImpl<PipelineQueueState>(this as PipelineQueueState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PipelineQueueState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PipelineQueueState&&(identical(other.current, _this.current) || other.current == _this.current)&&const DeepCollectionEquality().equals(other.upNextBookIds, _this.upNextBookIds)&&(identical(other.paused, _this.paused) || other.paused == _this.paused));
}


@override
int get hashCode {
  final _this = this as PipelineQueueState;
  return Object.hash(runtimeType,_this.current,const DeepCollectionEquality().hash(_this.upNextBookIds),_this.paused);
}

@override
String toString() {
  final _this = this as PipelineQueueState;
  return 'PipelineQueueState(current: ${_this.current}, upNextBookIds: ${_this.upNextBookIds}, paused: ${_this.paused})';
}


}

/// @nodoc
abstract mixin class $PipelineQueueStateCopyWith<$Res>  {
  factory $PipelineQueueStateCopyWith(PipelineQueueState value, $Res Function(PipelineQueueState) _then) = _$PipelineQueueStateCopyWithImpl;
@useResult
$Res call({
 BookPipeline? current, List<String> upNextBookIds, bool paused
});


$BookPipelineCopyWith<$Res>? get current;

}
/// @nodoc
class _$PipelineQueueStateCopyWithImpl<$Res>
    implements $PipelineQueueStateCopyWith<$Res> {
  _$PipelineQueueStateCopyWithImpl(this._self, this._then);

  final PipelineQueueState _self;
  final $Res Function(PipelineQueueState) _then;

/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = freezed,Object? upNextBookIds = null,Object? paused = null,}) {
  return _then(PipelineQueueState(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as BookPipeline?,upNextBookIds: null == upNextBookIds ? _self.upNextBookIds : upNextBookIds // ignore: cast_nullable_to_non_nullable
as List<String>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookPipelineCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $BookPipelineCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}


/// Adds pattern-matching-related methods to [PipelineQueueState].
extension PipelineQueueStatePatterns on PipelineQueueState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PipelineQueueState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PipelineQueueState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PipelineQueueState value)  $default,){
final _that = this;
switch (_that) {
case _PipelineQueueState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PipelineQueueState value)?  $default,){
final _that = this;
switch (_that) {
case _PipelineQueueState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookPipeline? current,  List<String> upNextBookIds,  bool paused)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PipelineQueueState() when $default != null:
return $default(_that.current,_that.upNextBookIds,_that.paused);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookPipeline? current,  List<String> upNextBookIds,  bool paused)  $default,) {final _that = this;
switch (_that) {
case _PipelineQueueState():
return $default(_that.current,_that.upNextBookIds,_that.paused);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookPipeline? current,  List<String> upNextBookIds,  bool paused)?  $default,) {final _that = this;
switch (_that) {
case _PipelineQueueState() when $default != null:
return $default(_that.current,_that.upNextBookIds,_that.paused);case _:
  return null;

}
}

}

/// @nodoc


class _PipelineQueueState implements PipelineQueueState {
  const _PipelineQueueState({this.current,  List<String> upNextBookIds = const [], this.paused = false}): _upNextBookIds = upNextBookIds;
  

@override final  BookPipeline? current;
 final  List<String> _upNextBookIds;
@override@JsonKey() List<String> get upNextBookIds {
  if (_upNextBookIds is EqualUnmodifiableListView) return _upNextBookIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upNextBookIds);
}

@override@JsonKey() final  bool paused;

/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PipelineQueueStateCopyWith<_PipelineQueueState> get copyWith => __$PipelineQueueStateCopyWithImpl<_PipelineQueueState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PipelineQueueState&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other.upNextBookIds, _upNextBookIds)&&(identical(other.paused, paused) || other.paused == paused));
}


@override
int get hashCode {
    return Object.hash(runtimeType,current,const DeepCollectionEquality().hash(_upNextBookIds),paused);
}

@override
String toString() {
    return 'PipelineQueueState(current: $current, upNextBookIds: $upNextBookIds, paused: $paused)';
}


}

/// @nodoc
abstract mixin class _$PipelineQueueStateCopyWith<$Res> implements $PipelineQueueStateCopyWith<$Res> {
  factory _$PipelineQueueStateCopyWith(_PipelineQueueState value, $Res Function(_PipelineQueueState) _then) = __$PipelineQueueStateCopyWithImpl;
@override @useResult
$Res call({
 BookPipeline? current, List<String> upNextBookIds, bool paused
});


@override $BookPipelineCopyWith<$Res>? get current;

}
/// @nodoc
class __$PipelineQueueStateCopyWithImpl<$Res>
    implements _$PipelineQueueStateCopyWith<$Res> {
  __$PipelineQueueStateCopyWithImpl(this._self, this._then);

  final _PipelineQueueState _self;
  final $Res Function(_PipelineQueueState) _then;

/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = freezed,Object? upNextBookIds = null,Object? paused = null,}) {
  return _then(_PipelineQueueState(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as BookPipeline?,upNextBookIds: null == upNextBookIds ? _self._upNextBookIds : upNextBookIds // ignore: cast_nullable_to_non_nullable
as List<String>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PipelineQueueState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookPipelineCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $BookPipelineCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}

// dart format on
