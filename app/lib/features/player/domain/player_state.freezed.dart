// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SleepTimer {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SleepTimer);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SleepTimer()';
}


}

/// @nodoc
class $SleepTimerCopyWith<$Res>  {
$SleepTimerCopyWith(SleepTimer _, $Res Function(SleepTimer) __);
}


/// Adds pattern-matching-related methods to [SleepTimer].
extension SleepTimerPatterns on SleepTimer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SleepTimerOff value)?  off,TResult Function( SleepTimerMinutes value)?  minutes,TResult Function( SleepTimerEndOfChapter value)?  endOfChapter,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SleepTimerOff() when off != null:
return off(_that);case SleepTimerMinutes() when minutes != null:
return minutes(_that);case SleepTimerEndOfChapter() when endOfChapter != null:
return endOfChapter(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SleepTimerOff value)  off,required TResult Function( SleepTimerMinutes value)  minutes,required TResult Function( SleepTimerEndOfChapter value)  endOfChapter,}){
final _that = this;
switch (_that) {
case SleepTimerOff():
return off(_that);case SleepTimerMinutes():
return minutes(_that);case SleepTimerEndOfChapter():
return endOfChapter(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SleepTimerOff value)?  off,TResult? Function( SleepTimerMinutes value)?  minutes,TResult? Function( SleepTimerEndOfChapter value)?  endOfChapter,}){
final _that = this;
switch (_that) {
case SleepTimerOff() when off != null:
return off(_that);case SleepTimerMinutes() when minutes != null:
return minutes(_that);case SleepTimerEndOfChapter() when endOfChapter != null:
return endOfChapter(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  off,TResult Function( int remainingMs)?  minutes,TResult Function()?  endOfChapter,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SleepTimerOff() when off != null:
return off();case SleepTimerMinutes() when minutes != null:
return minutes(_that.remainingMs);case SleepTimerEndOfChapter() when endOfChapter != null:
return endOfChapter();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  off,required TResult Function( int remainingMs)  minutes,required TResult Function()  endOfChapter,}) {final _that = this;
switch (_that) {
case SleepTimerOff():
return off();case SleepTimerMinutes():
return minutes(_that.remainingMs);case SleepTimerEndOfChapter():
return endOfChapter();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  off,TResult? Function( int remainingMs)?  minutes,TResult? Function()?  endOfChapter,}) {final _that = this;
switch (_that) {
case SleepTimerOff() when off != null:
return off();case SleepTimerMinutes() when minutes != null:
return minutes(_that.remainingMs);case SleepTimerEndOfChapter() when endOfChapter != null:
return endOfChapter();case _:
  return null;

}
}

}

/// @nodoc


class SleepTimerOff implements SleepTimer {
  const SleepTimerOff();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SleepTimerOff);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SleepTimer.off()';
}


}




/// @nodoc


class SleepTimerMinutes implements SleepTimer {
  const SleepTimerMinutes({required this.remainingMs});
  

 final  int remainingMs;

/// Create a copy of SleepTimer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SleepTimerMinutesCopyWith<SleepTimerMinutes> get copyWith => _$SleepTimerMinutesCopyWithImpl<SleepTimerMinutes>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SleepTimerMinutes&&(identical(other.remainingMs, remainingMs) || other.remainingMs == remainingMs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,remainingMs);
}

@override
String toString() {
    return 'SleepTimer.minutes(remainingMs: $remainingMs)';
}


}

/// @nodoc
abstract mixin class $SleepTimerMinutesCopyWith<$Res> implements $SleepTimerCopyWith<$Res> {
  factory $SleepTimerMinutesCopyWith(SleepTimerMinutes value, $Res Function(SleepTimerMinutes) _then) = _$SleepTimerMinutesCopyWithImpl;
@useResult
$Res call({
 int remainingMs
});




}
/// @nodoc
class _$SleepTimerMinutesCopyWithImpl<$Res>
    implements $SleepTimerMinutesCopyWith<$Res> {
  _$SleepTimerMinutesCopyWithImpl(this._self, this._then);

  final SleepTimerMinutes _self;
  final $Res Function(SleepTimerMinutes) _then;

/// Create a copy of SleepTimer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? remainingMs = null,}) {
  return _then(SleepTimerMinutes(
remainingMs: null == remainingMs ? _self.remainingMs : remainingMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SleepTimerEndOfChapter implements SleepTimer {
  const SleepTimerEndOfChapter();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SleepTimerEndOfChapter);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SleepTimer.endOfChapter()';
}


}




/// @nodoc
mixin _$PlayerState {

 String? get bookId; int get positionMs; bool get playing;/// Asked to play, but no sound yet: connecting or buffering.
 bool get loading; double get speed; double get volume; bool get transcriptVisible; SleepTimer get sleepTimer;
/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerStateCopyWith<PlayerState> get copyWith => _$PlayerStateCopyWithImpl<PlayerState>(this as PlayerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlayerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerState&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.positionMs, _this.positionMs) || other.positionMs == _this.positionMs)&&(identical(other.playing, _this.playing) || other.playing == _this.playing)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.volume, _this.volume) || other.volume == _this.volume)&&(identical(other.transcriptVisible, _this.transcriptVisible) || other.transcriptVisible == _this.transcriptVisible)&&(identical(other.sleepTimer, _this.sleepTimer) || other.sleepTimer == _this.sleepTimer));
}


@override
int get hashCode {
  final _this = this as PlayerState;
  return Object.hash(runtimeType,_this.bookId,_this.positionMs,_this.playing,_this.loading,_this.speed,_this.volume,_this.transcriptVisible,_this.sleepTimer);
}

@override
String toString() {
  final _this = this as PlayerState;
  return 'PlayerState(bookId: ${_this.bookId}, positionMs: ${_this.positionMs}, playing: ${_this.playing}, loading: ${_this.loading}, speed: ${_this.speed}, volume: ${_this.volume}, transcriptVisible: ${_this.transcriptVisible}, sleepTimer: ${_this.sleepTimer})';
}


}

/// @nodoc
abstract mixin class $PlayerStateCopyWith<$Res>  {
  factory $PlayerStateCopyWith(PlayerState value, $Res Function(PlayerState) _then) = _$PlayerStateCopyWithImpl;
@useResult
$Res call({
 String? bookId, int positionMs, bool playing, bool loading, double speed, double volume, bool transcriptVisible, SleepTimer sleepTimer
});


$SleepTimerCopyWith<$Res> get sleepTimer;

}
/// @nodoc
class _$PlayerStateCopyWithImpl<$Res>
    implements $PlayerStateCopyWith<$Res> {
  _$PlayerStateCopyWithImpl(this._self, this._then);

  final PlayerState _self;
  final $Res Function(PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = freezed,Object? positionMs = null,Object? playing = null,Object? loading = null,Object? speed = null,Object? volume = null,Object? transcriptVisible = null,Object? sleepTimer = null,}) {
  return _then(PlayerState(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,positionMs: null == positionMs ? _self.positionMs : positionMs // ignore: cast_nullable_to_non_nullable
as int,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,transcriptVisible: null == transcriptVisible ? _self.transcriptVisible : transcriptVisible // ignore: cast_nullable_to_non_nullable
as bool,sleepTimer: null == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer,
  ));
}
/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SleepTimerCopyWith<$Res> get sleepTimer {
  
  return $SleepTimerCopyWith<$Res>(_self.sleepTimer, (value) {
    return _then(_self.copyWith(sleepTimer: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlayerState].
extension PlayerStatePatterns on PlayerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerState value)  $default,){
final _that = this;
switch (_that) {
case _PlayerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerState value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? bookId,  int positionMs,  bool playing,  bool loading,  double speed,  double volume,  bool transcriptVisible,  SleepTimer sleepTimer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.bookId,_that.positionMs,_that.playing,_that.loading,_that.speed,_that.volume,_that.transcriptVisible,_that.sleepTimer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? bookId,  int positionMs,  bool playing,  bool loading,  double speed,  double volume,  bool transcriptVisible,  SleepTimer sleepTimer)  $default,) {final _that = this;
switch (_that) {
case _PlayerState():
return $default(_that.bookId,_that.positionMs,_that.playing,_that.loading,_that.speed,_that.volume,_that.transcriptVisible,_that.sleepTimer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? bookId,  int positionMs,  bool playing,  bool loading,  double speed,  double volume,  bool transcriptVisible,  SleepTimer sleepTimer)?  $default,) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.bookId,_that.positionMs,_that.playing,_that.loading,_that.speed,_that.volume,_that.transcriptVisible,_that.sleepTimer);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerState extends PlayerState {
  const _PlayerState({this.bookId, this.positionMs = 0, this.playing = false, this.loading = false, this.speed = 1.0, this.volume = 1.0, this.transcriptVisible = false, this.sleepTimer = const SleepTimer.off()}): super._();
  

@override final  String? bookId;
@override@JsonKey() final  int positionMs;
@override@JsonKey() final  bool playing;
/// Asked to play, but no sound yet: connecting or buffering.
@override@JsonKey() final  bool loading;
@override@JsonKey() final  double speed;
@override@JsonKey() final  double volume;
@override@JsonKey() final  bool transcriptVisible;
@override@JsonKey() final  SleepTimer sleepTimer;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerStateCopyWith<_PlayerState> get copyWith => __$PlayerStateCopyWithImpl<_PlayerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.positionMs, positionMs) || other.positionMs == positionMs)&&(identical(other.playing, playing) || other.playing == playing)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.transcriptVisible, transcriptVisible) || other.transcriptVisible == transcriptVisible)&&(identical(other.sleepTimer, sleepTimer) || other.sleepTimer == sleepTimer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,positionMs,playing,loading,speed,volume,transcriptVisible,sleepTimer);
}

@override
String toString() {
    return 'PlayerState(bookId: $bookId, positionMs: $positionMs, playing: $playing, loading: $loading, speed: $speed, volume: $volume, transcriptVisible: $transcriptVisible, sleepTimer: $sleepTimer)';
}


}

/// @nodoc
abstract mixin class _$PlayerStateCopyWith<$Res> implements $PlayerStateCopyWith<$Res> {
  factory _$PlayerStateCopyWith(_PlayerState value, $Res Function(_PlayerState) _then) = __$PlayerStateCopyWithImpl;
@override @useResult
$Res call({
 String? bookId, int positionMs, bool playing, bool loading, double speed, double volume, bool transcriptVisible, SleepTimer sleepTimer
});


@override $SleepTimerCopyWith<$Res> get sleepTimer;

}
/// @nodoc
class __$PlayerStateCopyWithImpl<$Res>
    implements _$PlayerStateCopyWith<$Res> {
  __$PlayerStateCopyWithImpl(this._self, this._then);

  final _PlayerState _self;
  final $Res Function(_PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = freezed,Object? positionMs = null,Object? playing = null,Object? loading = null,Object? speed = null,Object? volume = null,Object? transcriptVisible = null,Object? sleepTimer = null,}) {
  return _then(_PlayerState(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,positionMs: null == positionMs ? _self.positionMs : positionMs // ignore: cast_nullable_to_non_nullable
as int,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,transcriptVisible: null == transcriptVisible ? _self.transcriptVisible : transcriptVisible // ignore: cast_nullable_to_non_nullable
as bool,sleepTimer: null == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer,
  ));
}

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SleepTimerCopyWith<$Res> get sleepTimer {
  
  return $SleepTimerCopyWith<$Res>(_self.sleepTimer, (value) {
    return _then(_self.copyWith(sleepTimer: value));
  });
}
}

// dart format on
