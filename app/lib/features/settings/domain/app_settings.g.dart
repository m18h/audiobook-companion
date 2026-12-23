// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  serverUrl: json['serverUrl'] as String?,
  username: json['username'] as String?,
  userId: json['userId'] as String?,
  libraryId: json['libraryId'] as String?,
  lastBookId: json['lastBookId'] as String?,
  allowInsecureHttp: json['allowInsecureHttp'] as bool? ?? false,
  connected: json['connected'] as bool? ?? false,
  onboarded: json['onboarded'] as bool? ?? false,
  dioramaServerUrl: json['dioramaServerUrl'] as String?,
  spoilerProtection: json['spoilerProtection'] as bool? ?? true,
  processOnlyWhileCharging: json['processOnlyWhileCharging'] as bool? ?? true,
  downloadOnWifiOnly: json['downloadOnWifiOnly'] as bool? ?? true,
  artStyle:
      $enumDecodeNullable(_$ArtStyleEnumMap, json['artStyle']) ??
      ArtStyle.storybook,
  speechModel: $enumDecodeNullable(
    _$SpeechModelTierEnumMap,
    json['speechModel'],
  ),
  geminiKeySet: json['geminiKeySet'] as bool? ?? false,
  cloudTranscription: json['cloudTranscription'] as bool? ?? false,
  skipSeconds: (json['skipSeconds'] as num?)?.toInt() ?? 30,
  themePref:
      $enumDecodeNullable(_$ThemePrefEnumMap, json['themePref']) ??
      ThemePref.system,
  accentName: json['accentName'] as String? ?? 'Cobalt',
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'serverUrl': instance.serverUrl,
      'username': instance.username,
      'userId': instance.userId,
      'libraryId': instance.libraryId,
      'lastBookId': instance.lastBookId,
      'allowInsecureHttp': instance.allowInsecureHttp,
      'connected': instance.connected,
      'onboarded': instance.onboarded,
      'dioramaServerUrl': instance.dioramaServerUrl,
      'spoilerProtection': instance.spoilerProtection,
      'processOnlyWhileCharging': instance.processOnlyWhileCharging,
      'downloadOnWifiOnly': instance.downloadOnWifiOnly,
      'artStyle': _$ArtStyleEnumMap[instance.artStyle]!,
      'speechModel': _$SpeechModelTierEnumMap[instance.speechModel],
      'geminiKeySet': instance.geminiKeySet,
      'cloudTranscription': instance.cloudTranscription,
      'skipSeconds': instance.skipSeconds,
      'themePref': _$ThemePrefEnumMap[instance.themePref]!,
      'accentName': instance.accentName,
    };

const _$ArtStyleEnumMap = {
  ArtStyle.storybook: 'storybook',
  ArtStyle.painterly: 'painterly',
  ArtStyle.ink: 'ink',
};

const _$SpeechModelTierEnumMap = {
  SpeechModelTier.tiny: 'tiny',
  SpeechModelTier.small: 'small',
  SpeechModelTier.medium: 'medium',
  SpeechModelTier.large: 'large',
};

const _$ThemePrefEnumMap = {
  ThemePref.light: 'light',
  ThemePref.dark: 'dark',
  ThemePref.system: 'system',
};
