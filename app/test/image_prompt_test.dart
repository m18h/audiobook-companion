import 'package:audiobook_companion/features/ai/image_generation_service.dart';
import 'package:audiobook_companion/features/ai/image_prompts.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildImagePrompt', () {
    test('chapter art carries only that chapter and forbids cover text', () {
      final p = buildImagePrompt(
        kind: ImageKind.chapterArt,
        style: ArtStyle.storybook,
        bookTitle: 'The Salt Cartographer',
        author: 'Marisol Vane',
        chapterNumber: 3,
        chapterTitle: 'The Drowned Chart',
        chapterSummary: 'Ines finds a map that should not exist.',
      );
      expect(p, contains('The Salt Cartographer'));
      expect(p, contains('Chapter 3: The Drowned Chart'));
      expect(p, contains('Ines finds a map that should not exist.'));
      // The reference covers carry title lettering — never reproduce it.
      expect(p, contains('do NOT reproduce any text'));
      expect(p, contains('no text, lettering'));
      expect(p, contains('3:2 aspect ratio'));
    });

    test('portrait states the subject is fictional and not a real person', () {
      final p = buildImagePrompt(
        kind: ImageKind.portrait,
        style: ArtStyle.ink,
        bookTitle: 'B',
        entityName: 'Wren Halloway',
        entityRole: 'Lighthouse keeper',
        entityDescription: 'Weathered, quiet, salt-bleached coat.',
      );
      expect(p, contains('Wren Halloway'));
      expect(p, contains('Lighthouse keeper'));
      expect(p, contains('must not resemble any real person'));
      expect(p, contains('ink and wash'));
      expect(p, contains('4:5 aspect ratio'));
    });

    test('place art excludes people; alt look varies pose', () {
      final place = buildImagePrompt(
        kind: ImageKind.placeArt,
        style: ArtStyle.painterly,
        bookTitle: 'B',
        entityName: 'Harbourlight',
      );
      expect(place, contains('no people in frame'));

      final alt = buildImagePrompt(
        kind: ImageKind.altLook,
        style: ArtStyle.painterly,
        bookTitle: 'B',
        entityName: 'Wren',
        variantIndex: 1,
      );
      expect(alt, contains('variant 2'));
      expect(alt, contains('vary the pose'));
    });

    test('missing optional story facts degrade without empty labels', () {
      final p = buildImagePrompt(
        kind: ImageKind.chapterArt,
        style: ArtStyle.storybook,
        bookTitle: 'B',
        chapterNumber: 1,
        chapterTitle: '',
        chapterSummary: '',
      );
      expect(p, isNot(contains('What happens in this chapter:')));
      expect(p, isNot(contains('by null')));
      expect(p, contains('Chapter 1'));
    });
  });

  group('imageCacheKey', () {
    const prompt = 'draw a thing';
    const refs = ['https://s/a.jpg', 'https://s/b.jpg'];

    test('is stable for identical inputs', () {
      final a = imageCacheKey(
          prompt: prompt,
          artStyle: ArtStyle.ink,
          referenceUrls: refs,
          model: 'm');
      final b = imageCacheKey(
          prompt: prompt,
          artStyle: ArtStyle.ink,
          referenceUrls: refs,
          model: 'm');
      expect(a, b);
    });

    test('changes when the reference set changes', () {
      final a = imageCacheKey(
          prompt: prompt,
          artStyle: ArtStyle.ink,
          referenceUrls: refs,
          model: 'm');
      // A new series sibling appears → art must regenerate, not serve stale.
      final b = imageCacheKey(
          prompt: prompt,
          artStyle: ArtStyle.ink,
          referenceUrls: [...refs, 'https://s/c.jpg'],
          model: 'm');
      expect(a, isNot(b));
    });

    test('changes with art style and with model', () {
      final base = imageCacheKey(
          prompt: prompt,
          artStyle: ArtStyle.ink,
          referenceUrls: refs,
          model: 'm');
      expect(
          base,
          isNot(imageCacheKey(
              prompt: prompt,
              artStyle: ArtStyle.storybook,
              referenceUrls: refs,
              model: 'm')));
      expect(
          base,
          isNot(imageCacheKey(
              prompt: prompt,
              artStyle: ArtStyle.ink,
              referenceUrls: refs,
              model: 'm2')));
    });
  });
}
