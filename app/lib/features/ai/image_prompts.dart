import '../settings/domain/app_settings.dart';

/// Bump when any template below changes — it is part of every image cache
/// key, so a bump regenerates art instead of serving stale pixels.
const kImagePromptVersion = 1;

enum ImageKind { chapterArt, portrait, placeArt, altLook }

extension ImageKindInfo on ImageKind {
  /// Aspect ratios match the UI slots the art lands in.
  String get aspectRatio => switch (this) {
        ImageKind.chapterArt => '3:2',
        ImageKind.placeArt => '3:2',
        ImageKind.portrait => '4:5',
        ImageKind.altLook => '3:4',
      };

  String get slug => switch (this) {
        ImageKind.chapterArt => 'chapter',
        ImageKind.portrait => 'portrait',
        ImageKind.placeArt => 'place',
        ImageKind.altLook => 'altlook',
      };
}

/// The look, per the user's Art style setting. Deliberately about medium
/// and technique, not subject — the subject block carries the story.
String _styleDirection(ArtStyle style) => switch (style) {
      ArtStyle.storybook =>
        'Illustration style: modern storybook illustration — clean confident '
            'linework, flat layered shapes, warm limited palette, gentle '
            'paper-grain texture. Picture-book craft for adults, not cartoonish.',
      ArtStyle.painterly =>
        'Illustration style: painterly digital illustration — visible brush '
            'strokes, soft edges, rich atmospheric light, layered colour. '
            'Evocative and cinematic rather than photoreal.',
      ArtStyle.ink =>
        'Illustration style: ink and wash — bold black ink linework, '
            'cross-hatching for shadow, restrained washes of one or two muted '
            'colours over a paper-white ground. Graphic and high-contrast.',
    };

/// How to treat the attached covers. The explicit "do not copy" clauses
/// matter: book covers carry title text, author names and logos, and the
/// model will happily reproduce them into the artwork if not told otherwise.
const _referenceDirection =
    'The attached images are the cover art for this audiobook (and, when '
    'present, other covers from the same series). Use them ONLY as a style '
    'reference: match their palette, lighting, level of stylisation and '
    'illustration technique so the artwork feels like it belongs on the same '
    'shelf. Do NOT copy their composition, and do NOT reproduce any text, '
    'title lettering, author names, logos, badges or borders from them.';

/// Hard constraints every image shares.
const _constraints =
    'Hard requirements: no text, lettering, captions, watermarks, signatures '
    'or UI of any kind anywhere in the image. No collage, no panels, no '
    'frames. A single coherent illustrated scene.';

/// Builds the prompt sent alongside the reference covers.
///
/// Spoiler safety: callers pass only story facts the listener has already
/// reached — chapter art uses that chapter's own summary, and portraits use
/// the description as of the chapter the character is first heard in. The
/// prompt text itself never asks the model to infer beyond what it is given.
String buildImagePrompt({
  required ImageKind kind,
  required ArtStyle style,
  required String bookTitle,
  String? author,
  // Chapter art
  int? chapterNumber,
  String? chapterTitle,
  String? chapterSummary,
  // Entity art
  String? entityName,
  String? entityRole,
  String? entityDescription,
  // Alt looks
  int? variantIndex,
}) {
  final buffer = StringBuffer();

  buffer.writeln(switch (kind) {
    ImageKind.chapterArt =>
      'Create a single key-scene illustration for one chapter of the '
          'audiobook "$bookTitle"${author == null ? '' : ' by $author'}.',
    ImageKind.portrait =>
      'Create a single character portrait for the audiobook '
          '"$bookTitle"${author == null ? '' : ' by $author'}.',
    ImageKind.placeArt =>
      'Create a single establishing illustration of a location from the '
          'audiobook "$bookTitle"${author == null ? '' : ' by $author'}.',
    ImageKind.altLook =>
      'Create an alternative character portrait (variant '
          '${(variantIndex ?? 0) + 1}) for the audiobook "$bookTitle"'
          '${author == null ? '' : ' by $author'}.',
  });
  buffer.writeln();

  // --- Subject -------------------------------------------------------------
  switch (kind) {
    case ImageKind.chapterArt:
      buffer.writeln('Chapter ${chapterNumber ?? 1}'
          '${(chapterTitle ?? '').isEmpty ? '' : ': $chapterTitle'}');
      if ((chapterSummary ?? '').isNotEmpty) {
        buffer.writeln('What happens in this chapter: $chapterSummary');
      }
      buffer.writeln(
          'Illustrate the single most visually striking moment implied by '
          'that summary. Favour atmosphere, place and action over faces; if '
          'people appear, keep them small in frame or turned away.');
    case ImageKind.portrait:
    case ImageKind.altLook:
      buffer.writeln('Character: ${entityName ?? 'an unnamed figure'}');
      if ((entityRole ?? '').isNotEmpty) {
        buffer.writeln('Role in the story: $entityRole');
      }
      if ((entityDescription ?? '').isNotEmpty) {
        buffer.writeln('What is known about them so far: $entityDescription');
      }
      buffer.writeln(
          'A waist-up portrait of this fictional character, facing the '
          'viewer, in a setting that suits them. Invent a plausible '
          'appearance from the description — this is an imagined fictional '
          'person, not a real individual, and must not resemble any real '
          'person or celebrity.');
      if (kind == ImageKind.altLook) {
        buffer.writeln(
            'This is an alternative interpretation: keep the same character, '
            'wardrobe register and mood, but vary the pose, angle and '
            'lighting from a straightforward front-facing portrait.');
      }
    case ImageKind.placeArt:
      buffer.writeln('Place: ${entityName ?? 'an unnamed location'}');
      if ((entityRole ?? '').isNotEmpty) {
        buffer.writeln('Its role in the story: $entityRole');
      }
      if ((entityDescription ?? '').isNotEmpty) {
        buffer.writeln('What is known about it so far: $entityDescription');
      }
      buffer.writeln(
          'An establishing view of this location with no people in frame.');
  }

  // --- Style + rules -------------------------------------------------------
  buffer
    ..writeln()
    ..writeln(_styleDirection(style))
    ..writeln()
    ..writeln(_referenceDirection)
    ..writeln()
    ..writeln(_constraints)
    ..writeln('Composition: ${kind.aspectRatio} aspect ratio.');

  return buffer.toString().trim();
}
