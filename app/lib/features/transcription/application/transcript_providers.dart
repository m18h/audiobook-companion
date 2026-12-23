import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/mock_transcript_repository.dart';
import '../domain/transcript_repository.dart';

part 'transcript_providers.g.dart';

@Riverpod(keepAlive: true)
TranscriptRepository transcriptRepository(Ref ref) =>
    MockTranscriptRepository();
