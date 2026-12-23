// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 String? get serverUrl; String? get username; String? get userId; String? get libraryId; String? get lastBookId; bool get allowInsecureHttp; bool get connected; bool get onboarded; String? get dioramaServerUrl; bool get spoilerProtection; bool get processOnlyWhileCharging; bool get downloadOnWifiOnly; ArtStyle get artStyle; SpeechModelTier? get speechModel; bool get geminiKeySet; bool get cloudTranscription; int get skipSeconds; ThemePref get themePref; String get accentName;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.serverUrl, _this.serverUrl) || other.serverUrl == _this.serverUrl)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.libraryId, _this.libraryId) || other.libraryId == _this.libraryId)&&(identical(other.lastBookId, _this.lastBookId) || other.lastBookId == _this.lastBookId)&&(identical(other.allowInsecureHttp, _this.allowInsecureHttp) || other.allowInsecureHttp == _this.allowInsecureHttp)&&(identical(other.connected, _this.connected) || other.connected == _this.connected)&&(identical(other.onboarded, _this.onboarded) || other.onboarded == _this.onboarded)&&(identical(other.dioramaServerUrl, _this.dioramaServerUrl) || other.dioramaServerUrl == _this.dioramaServerUrl)&&(identical(other.spoilerProtection, _this.spoilerProtection) || other.spoilerProtection == _this.spoilerProtection)&&(identical(other.processOnlyWhileCharging, _this.processOnlyWhileCharging) || other.processOnlyWhileCharging == _this.processOnlyWhileCharging)&&(identical(other.downloadOnWifiOnly, _this.downloadOnWifiOnly) || other.downloadOnWifiOnly == _this.downloadOnWifiOnly)&&(identical(other.artStyle, _this.artStyle) || other.artStyle == _this.artStyle)&&(identical(other.speechModel, _this.speechModel) || other.speechModel == _this.speechModel)&&(identical(other.geminiKeySet, _this.geminiKeySet) || other.geminiKeySet == _this.geminiKeySet)&&(identical(other.cloudTranscription, _this.cloudTranscription) || other.cloudTranscription == _this.cloudTranscription)&&(identical(other.skipSeconds, _this.skipSeconds) || other.skipSeconds == _this.skipSeconds)&&(identical(other.themePref, _this.themePref) || other.themePref == _this.themePref)&&(identical(other.accentName, _this.accentName) || other.accentName == _this.accentName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.serverUrl,_this.username,_this.userId,_this.libraryId,_this.lastBookId,_this.allowInsecureHttp,_this.connected,_this.onboarded,_this.dioramaServerUrl,_this.spoilerProtection,_this.processOnlyWhileCharging,_this.downloadOnWifiOnly,_this.artStyle,_this.speechModel,_this.geminiKeySet,_this.cloudTranscription,_this.skipSeconds,_this.themePref,_this.accentName]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(serverUrl: ${_this.serverUrl}, username: ${_this.username}, userId: ${_this.userId}, libraryId: ${_this.libraryId}, lastBookId: ${_this.lastBookId}, allowInsecureHttp: ${_this.allowInsecureHttp}, connected: ${_this.connected}, onboarded: ${_this.onboarded}, dioramaServerUrl: ${_this.dioramaServerUrl}, spoilerProtection: ${_this.spoilerProtection}, processOnlyWhileCharging: ${_this.processOnlyWhileCharging}, downloadOnWifiOnly: ${_this.downloadOnWifiOnly}, artStyle: ${_this.artStyle}, speechModel: ${_this.speechModel}, geminiKeySet: ${_this.geminiKeySet}, cloudTranscription: ${_this.cloudTranscription}, skipSeconds: ${_this.skipSeconds}, themePref: ${_this.themePref}, accentName: ${_this.accentName})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String? serverUrl, String? username, String? userId, String? libraryId, String? lastBookId, bool allowInsecureHttp, bool connected, bool onboarded, String? dioramaServerUrl, bool spoilerProtection, bool processOnlyWhileCharging, bool downloadOnWifiOnly, ArtStyle artStyle, SpeechModelTier? speechModel, bool geminiKeySet, bool cloudTranscription, int skipSeconds, ThemePref themePref, String accentName
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverUrl = freezed,Object? username = freezed,Object? userId = freezed,Object? libraryId = freezed,Object? lastBookId = freezed,Object? allowInsecureHttp = null,Object? connected = null,Object? onboarded = null,Object? dioramaServerUrl = freezed,Object? spoilerProtection = null,Object? processOnlyWhileCharging = null,Object? downloadOnWifiOnly = null,Object? artStyle = null,Object? speechModel = freezed,Object? geminiKeySet = null,Object? cloudTranscription = null,Object? skipSeconds = null,Object? themePref = null,Object? accentName = null,}) {
  return _then(AppSettings(
serverUrl: freezed == serverUrl ? _self.serverUrl : serverUrl // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,libraryId: freezed == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as String?,lastBookId: freezed == lastBookId ? _self.lastBookId : lastBookId // ignore: cast_nullable_to_non_nullable
as String?,allowInsecureHttp: null == allowInsecureHttp ? _self.allowInsecureHttp : allowInsecureHttp // ignore: cast_nullable_to_non_nullable
as bool,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,dioramaServerUrl: freezed == dioramaServerUrl ? _self.dioramaServerUrl : dioramaServerUrl // ignore: cast_nullable_to_non_nullable
as String?,spoilerProtection: null == spoilerProtection ? _self.spoilerProtection : spoilerProtection // ignore: cast_nullable_to_non_nullable
as bool,processOnlyWhileCharging: null == processOnlyWhileCharging ? _self.processOnlyWhileCharging : processOnlyWhileCharging // ignore: cast_nullable_to_non_nullable
as bool,downloadOnWifiOnly: null == downloadOnWifiOnly ? _self.downloadOnWifiOnly : downloadOnWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,artStyle: null == artStyle ? _self.artStyle : artStyle // ignore: cast_nullable_to_non_nullable
as ArtStyle,speechModel: freezed == speechModel ? _self.speechModel : speechModel // ignore: cast_nullable_to_non_nullable
as SpeechModelTier?,geminiKeySet: null == geminiKeySet ? _self.geminiKeySet : geminiKeySet // ignore: cast_nullable_to_non_nullable
as bool,cloudTranscription: null == cloudTranscription ? _self.cloudTranscription : cloudTranscription // ignore: cast_nullable_to_non_nullable
as bool,skipSeconds: null == skipSeconds ? _self.skipSeconds : skipSeconds // ignore: cast_nullable_to_non_nullable
as int,themePref: null == themePref ? _self.themePref : themePref // ignore: cast_nullable_to_non_nullable
as ThemePref,accentName: null == accentName ? _self.accentName : accentName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? serverUrl,  String? username,  String? userId,  String? libraryId,  String? lastBookId,  bool allowInsecureHttp,  bool connected,  bool onboarded,  String? dioramaServerUrl,  bool spoilerProtection,  bool processOnlyWhileCharging,  bool downloadOnWifiOnly,  ArtStyle artStyle,  SpeechModelTier? speechModel,  bool geminiKeySet,  bool cloudTranscription,  int skipSeconds,  ThemePref themePref,  String accentName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.serverUrl,_that.username,_that.userId,_that.libraryId,_that.lastBookId,_that.allowInsecureHttp,_that.connected,_that.onboarded,_that.dioramaServerUrl,_that.spoilerProtection,_that.processOnlyWhileCharging,_that.downloadOnWifiOnly,_that.artStyle,_that.speechModel,_that.geminiKeySet,_that.cloudTranscription,_that.skipSeconds,_that.themePref,_that.accentName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? serverUrl,  String? username,  String? userId,  String? libraryId,  String? lastBookId,  bool allowInsecureHttp,  bool connected,  bool onboarded,  String? dioramaServerUrl,  bool spoilerProtection,  bool processOnlyWhileCharging,  bool downloadOnWifiOnly,  ArtStyle artStyle,  SpeechModelTier? speechModel,  bool geminiKeySet,  bool cloudTranscription,  int skipSeconds,  ThemePref themePref,  String accentName)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.serverUrl,_that.username,_that.userId,_that.libraryId,_that.lastBookId,_that.allowInsecureHttp,_that.connected,_that.onboarded,_that.dioramaServerUrl,_that.spoilerProtection,_that.processOnlyWhileCharging,_that.downloadOnWifiOnly,_that.artStyle,_that.speechModel,_that.geminiKeySet,_that.cloudTranscription,_that.skipSeconds,_that.themePref,_that.accentName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? serverUrl,  String? username,  String? userId,  String? libraryId,  String? lastBookId,  bool allowInsecureHttp,  bool connected,  bool onboarded,  String? dioramaServerUrl,  bool spoilerProtection,  bool processOnlyWhileCharging,  bool downloadOnWifiOnly,  ArtStyle artStyle,  SpeechModelTier? speechModel,  bool geminiKeySet,  bool cloudTranscription,  int skipSeconds,  ThemePref themePref,  String accentName)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.serverUrl,_that.username,_that.userId,_that.libraryId,_that.lastBookId,_that.allowInsecureHttp,_that.connected,_that.onboarded,_that.dioramaServerUrl,_that.spoilerProtection,_that.processOnlyWhileCharging,_that.downloadOnWifiOnly,_that.artStyle,_that.speechModel,_that.geminiKeySet,_that.cloudTranscription,_that.skipSeconds,_that.themePref,_that.accentName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings extends AppSettings {
  const _AppSettings({this.serverUrl, this.username, this.userId, this.libraryId, this.lastBookId, this.allowInsecureHttp = false, this.connected = false, this.onboarded = false, this.dioramaServerUrl, this.spoilerProtection = true, this.processOnlyWhileCharging = true, this.downloadOnWifiOnly = true, this.artStyle = ArtStyle.storybook, this.speechModel, this.geminiKeySet = false, this.cloudTranscription = false, this.skipSeconds = 30, this.themePref = ThemePref.system, this.accentName = 'Cobalt'}): super._();
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override final  String? serverUrl;
@override final  String? username;
@override final  String? userId;
@override final  String? libraryId;
@override final  String? lastBookId;
@override@JsonKey() final  bool allowInsecureHttp;
@override@JsonKey() final  bool connected;
@override@JsonKey() final  bool onboarded;
@override final  String? dioramaServerUrl;
@override@JsonKey() final  bool spoilerProtection;
@override@JsonKey() final  bool processOnlyWhileCharging;
@override@JsonKey() final  bool downloadOnWifiOnly;
@override@JsonKey() final  ArtStyle artStyle;
@override final  SpeechModelTier? speechModel;
@override@JsonKey() final  bool geminiKeySet;
@override@JsonKey() final  bool cloudTranscription;
@override@JsonKey() final  int skipSeconds;
@override@JsonKey() final  ThemePref themePref;
@override@JsonKey() final  String accentName;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.serverUrl, serverUrl) || other.serverUrl == serverUrl)&&(identical(other.username, username) || other.username == username)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.libraryId, libraryId) || other.libraryId == libraryId)&&(identical(other.lastBookId, lastBookId) || other.lastBookId == lastBookId)&&(identical(other.allowInsecureHttp, allowInsecureHttp) || other.allowInsecureHttp == allowInsecureHttp)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.onboarded, onboarded) || other.onboarded == onboarded)&&(identical(other.dioramaServerUrl, dioramaServerUrl) || other.dioramaServerUrl == dioramaServerUrl)&&(identical(other.spoilerProtection, spoilerProtection) || other.spoilerProtection == spoilerProtection)&&(identical(other.processOnlyWhileCharging, processOnlyWhileCharging) || other.processOnlyWhileCharging == processOnlyWhileCharging)&&(identical(other.downloadOnWifiOnly, downloadOnWifiOnly) || other.downloadOnWifiOnly == downloadOnWifiOnly)&&(identical(other.artStyle, artStyle) || other.artStyle == artStyle)&&(identical(other.speechModel, speechModel) || other.speechModel == speechModel)&&(identical(other.geminiKeySet, geminiKeySet) || other.geminiKeySet == geminiKeySet)&&(identical(other.cloudTranscription, cloudTranscription) || other.cloudTranscription == cloudTranscription)&&(identical(other.skipSeconds, skipSeconds) || other.skipSeconds == skipSeconds)&&(identical(other.themePref, themePref) || other.themePref == themePref)&&(identical(other.accentName, accentName) || other.accentName == accentName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,serverUrl,username,userId,libraryId,lastBookId,allowInsecureHttp,connected,onboarded,dioramaServerUrl,spoilerProtection,processOnlyWhileCharging,downloadOnWifiOnly,artStyle,speechModel,geminiKeySet,cloudTranscription,skipSeconds,themePref,accentName]);
}

@override
String toString() {
    return 'AppSettings(serverUrl: $serverUrl, username: $username, userId: $userId, libraryId: $libraryId, lastBookId: $lastBookId, allowInsecureHttp: $allowInsecureHttp, connected: $connected, onboarded: $onboarded, dioramaServerUrl: $dioramaServerUrl, spoilerProtection: $spoilerProtection, processOnlyWhileCharging: $processOnlyWhileCharging, downloadOnWifiOnly: $downloadOnWifiOnly, artStyle: $artStyle, speechModel: $speechModel, geminiKeySet: $geminiKeySet, cloudTranscription: $cloudTranscription, skipSeconds: $skipSeconds, themePref: $themePref, accentName: $accentName)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String? serverUrl, String? username, String? userId, String? libraryId, String? lastBookId, bool allowInsecureHttp, bool connected, bool onboarded, String? dioramaServerUrl, bool spoilerProtection, bool processOnlyWhileCharging, bool downloadOnWifiOnly, ArtStyle artStyle, SpeechModelTier? speechModel, bool geminiKeySet, bool cloudTranscription, int skipSeconds, ThemePref themePref, String accentName
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverUrl = freezed,Object? username = freezed,Object? userId = freezed,Object? libraryId = freezed,Object? lastBookId = freezed,Object? allowInsecureHttp = null,Object? connected = null,Object? onboarded = null,Object? dioramaServerUrl = freezed,Object? spoilerProtection = null,Object? processOnlyWhileCharging = null,Object? downloadOnWifiOnly = null,Object? artStyle = null,Object? speechModel = freezed,Object? geminiKeySet = null,Object? cloudTranscription = null,Object? skipSeconds = null,Object? themePref = null,Object? accentName = null,}) {
  return _then(_AppSettings(
serverUrl: freezed == serverUrl ? _self.serverUrl : serverUrl // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,libraryId: freezed == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as String?,lastBookId: freezed == lastBookId ? _self.lastBookId : lastBookId // ignore: cast_nullable_to_non_nullable
as String?,allowInsecureHttp: null == allowInsecureHttp ? _self.allowInsecureHttp : allowInsecureHttp // ignore: cast_nullable_to_non_nullable
as bool,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,dioramaServerUrl: freezed == dioramaServerUrl ? _self.dioramaServerUrl : dioramaServerUrl // ignore: cast_nullable_to_non_nullable
as String?,spoilerProtection: null == spoilerProtection ? _self.spoilerProtection : spoilerProtection // ignore: cast_nullable_to_non_nullable
as bool,processOnlyWhileCharging: null == processOnlyWhileCharging ? _self.processOnlyWhileCharging : processOnlyWhileCharging // ignore: cast_nullable_to_non_nullable
as bool,downloadOnWifiOnly: null == downloadOnWifiOnly ? _self.downloadOnWifiOnly : downloadOnWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,artStyle: null == artStyle ? _self.artStyle : artStyle // ignore: cast_nullable_to_non_nullable
as ArtStyle,speechModel: freezed == speechModel ? _self.speechModel : speechModel // ignore: cast_nullable_to_non_nullable
as SpeechModelTier?,geminiKeySet: null == geminiKeySet ? _self.geminiKeySet : geminiKeySet // ignore: cast_nullable_to_non_nullable
as bool,cloudTranscription: null == cloudTranscription ? _self.cloudTranscription : cloudTranscription // ignore: cast_nullable_to_non_nullable
as bool,skipSeconds: null == skipSeconds ? _self.skipSeconds : skipSeconds // ignore: cast_nullable_to_non_nullable
as int,themePref: null == themePref ? _self.themePref : themePref // ignore: cast_nullable_to_non_nullable
as ThemePref,accentName: null == accentName ? _self.accentName : accentName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
