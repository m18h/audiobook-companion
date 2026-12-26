import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../app/toast.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/utils/mock_flags.dart';
import '../../ai/gemini_api.dart';
import '../../pipeline/application/pipeline_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';

enum _DlState { idle, downloading, done }

enum _Step { model, key, style }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _index = 0;

  /// A Companion server brings its own speech model and Gemini key, so only
  /// the art style is left to choose.
  late final List<_Step> _steps =
      ref.read(settingsControllerProvider).viaCompanion
          ? const [_Step.style]
          : _Step.values;

  _Step get _step => _steps[_index];
  bool get _isLast => _index == _steps.length - 1;
  SpeechModelTier _model = SpeechModelTier.small;
  _DlState _dl = _DlState.idle;
  double _dlProgress = 0;
  Timer? _dlTimer;
  final _keyController = TextEditingController();
  bool _keyValid = false;
  bool _validatingKey = false;
  ArtStyle _artStyle = ArtStyle.storybook;

  @override
  void dispose() {
    _dlTimer?.cancel();
    _keyController.dispose();
    super.dispose();
  }

  void _startDownload() {
    setState(() {
      _dl = _DlState.downloading;
      _dlProgress = 0;
    });
    if (mockSignedIn) {
      // Demo: simulated model download.
      _dlTimer = Timer.periodic(const Duration(milliseconds: 120), (t) {
        setState(() {
          _dlProgress += 4;
          if (_dlProgress >= 100) {
            _dlProgress = 100;
            _dl = _DlState.done;
            t.cancel();
          }
        });
      });
      return;
    }
    // Real download via whisper_ggml (no granular progress — animate
    // indeterminately until it completes).
    _dlTimer = Timer.periodic(const Duration(milliseconds: 300), (t) {
      setState(() => _dlProgress = (_dlProgress + 3) % 100);
    });
    ref
        .read(transcriptionEngineProvider)
        .downloadModel(_model)
        .then((_) {
      if (!mounted) return;
      _dlTimer?.cancel();
      setState(() {
        _dlProgress = 100;
        _dl = _DlState.done;
      });
    }).catchError((Object e) {
      if (!mounted) return;
      _dlTimer?.cancel();
      setState(() {
        _dl = _DlState.idle;
        _dlProgress = 0;
      });
      ref
          .read(toastControllerProvider.notifier)
          .show('Model download failed — check your connection');
    });
  }

  void _cancelDownload() {
    _dlTimer?.cancel();
    setState(() {
      _dl = _DlState.idle;
      _dlProgress = 0;
    });
  }

  Future<void> _validateKey() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) return;
    setState(() => _validatingKey = true);
    if (mockSignedIn) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _validatingKey = false;
        _keyValid = key.length >= 8;
      });
      return;
    }
    try {
      final ok = await ref.read(geminiApiProvider).validateKey(key);
      if (ok) await ref.read(secureStoreProvider).writeGeminiKey(key);
      if (!mounted) return;
      setState(() {
        _validatingKey = false;
        _keyValid = ok;
      });
      if (!ok) {
        ref
            .read(toastControllerProvider.notifier)
            .show('That key was rejected by Gemini');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _validatingKey = false);
      ref
          .read(toastControllerProvider.notifier)
          .show('Couldn’t reach Gemini — check your network');
    }
  }

  bool get _canNext => switch (_step) {
        _Step.model => _dl == _DlState.done,
        // Gemini key is skippable; generation just stays off.
        _Step.key || _Step.style => true,
      };

  void _next() {
    if (!_isLast) {
      setState(() => _index++);
      return;
    }
    // Dismiss the keyboard and let this frame finish before mutations that
    // kick the pipeline and trigger the router redirect — mutating during
    // route teardown trips the framework's InheritedElement assertion.
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = ref.read(settingsControllerProvider.notifier);
      if (_steps.contains(_Step.model)) {
        settings.setSpeechModel(_model);
        settings.setGeminiKeySet(_keyValid);
      }
      settings.setArtStyle(_artStyle);
      settings.completeOnboarding();
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_steps.length > 1) ...[
                    Text('STEP ${_index + 1} OF ${_steps.length}',
                        style: neo.mono(10)),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    switch (_step) {
                      _Step.model => 'Pick a speech model',
                      _Step.key => 'Your Gemini key',
                      _Step.style => 'Almost ready',
                    },
                    style: neo.display(26, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    switch (_step) {
                      _Step.model =>
                        'Books are transcribed on this device. Bigger models hear '
                            'more, smaller ones keep up with fast listening.',
                      _Step.key =>
                        'Characters, places and art are generated with your own '
                            'Google Gemini API key. You can add it later in Settings.',
                      _Step.style =>
                        'Choose how new books should be illustrated.',
                    },
                    style: neo.body(14, color: neo.muted, height: 1.4),
                  ),
                  const SizedBox(height: 22),
                  switch (_step) {
                    _Step.model => _modelStep(neo),
                    _Step.key => _keyStep(neo),
                    _Step.style => _styleStep(neo),
                  },
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_index > 0)
                        NeoButton(
                          label: 'Back',
                          style: NeoButtonStyle.outline,
                          onTap: () => setState(() => _index--),
                        ),
                      const Spacer(),
                      if (_step == _Step.key && !_keyValid)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: NeoButton(
                            label: 'Skip for now',
                            style: NeoButtonStyle.outline,
                            onTap: _next,
                          ),
                        ),
                      NeoButton(
                        label: _isLast ? 'Start listening' : 'Continue',
                        onTap: _canNext ? _next : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modelStep(NeoTokens neo) {
    return Column(
      children: [
        for (final tier in SpeechModelTier.values) ...[
          GestureDetector(
            onTap: _dl == _DlState.downloading
                ? null
                : () => setState(() {
                      _model = tier;
                      _dl = _DlState.idle;
                      _dlProgress = 0;
                    }),
            child: NeoCard(
              background: _model == tier ? neo.card : neo.bg,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: neo.border(),
                      color: _model == tier ? neo.accent : neo.card,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(tier.label,
                              style:
                                  neo.display(15, weight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Text(tier.size, style: neo.mono(10)),
                          if (tier == SpeechModelTier.small) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: neo.accent,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text('RECOMMENDED',
                                  style: neo.mono(8, color: neo.inv)),
                            ),
                          ],
                        ]),
                        const SizedBox(height: 3),
                        Text(tier.note,
                            style: neo.body(12, color: neo.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Pips(label: 'SPEED', count: tier.speedPips),
                  const SizedBox(width: 10),
                  _Pips(label: 'DETAIL', count: tier.accuracyPips),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        if (_dl == _DlState.idle)
          NeoButton(
              label: 'Download ${_model.label} · ${_model.size}',
              expand: true,
              onTap: _startDownload)
        else if (_dl == _DlState.downloading)
          NeoCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                      child: Text('Downloading ${_model.label}…',
                          style: neo.display(14, weight: FontWeight.w500))),
                  GestureDetector(
                    onTap: _cancelDownload,
                    child: Text('Cancel',
                        style: neo.body(13, color: neo.danger)),
                  ),
                ]),
                const SizedBox(height: 10),
                NeoProgressBar(value: _dlProgress / 100),
                const SizedBox(height: 6),
                Text('${_dlProgress.round()}% of ${_model.size}',
                    style: neo.mono(10)),
              ],
            ),
          )
        else
          NeoCard(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Text('✓', style: neo.display(16, color: neo.good)),
              const SizedBox(width: 10),
              Text('${_model.label} installed · ${_model.size}',
                  style: neo.display(14, weight: FontWeight.w500)),
            ]),
          ),
      ],
    );
  }

  Widget _keyStep(NeoTokens neo) {
    return NeoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('GEMINI API KEY', style: neo.mono(9)),
          const SizedBox(height: 6),
          TextField(
            controller: _keyController,
            obscureText: true,
            autocorrect: false,
            style: neo.body(14),
            onChanged: (_) => setState(() => _keyValid = false),
            decoration: InputDecoration(
              hintText: 'AIza…',
              hintStyle: neo.body(14, color: neo.muted),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: neo.ink, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: neo.accent, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              NeoButton(
                label: _validatingKey
                    ? 'Checking…'
                    : _keyValid
                        ? '✓ Key works'
                        : 'Validate key',
                style: NeoButtonStyle.outline,
                onTap: _validatingKey ? null : _validateKey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Stored securely on this device. Only transcript text is '
                  'ever sent to it.',
                  style: neo.body(11, color: neo.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _styleStep(NeoTokens neo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ART STYLE', style: neo.mono(9)),
        const SizedBox(height: 10),
        NeoSegmented<ArtStyle>(
          options: ArtStyle.values,
          labelOf: (s) => s.label,
          selected: _artStyle,
          onChanged: (s) => setState(() => _artStyle = s),
        ),
        const SizedBox(height: 8),
        Text('Applies to newly processed books. The book’s own cover guides '
            'every illustration.',
            style: neo.body(12, color: neo.muted)),
        const SizedBox(height: 20),
        NeoCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_steps.contains(_Step.model)) ...[
                _summaryRow(neo, 'Speech model',
                    '${_model.label} · ${_model.size}'),
                _summaryRow(
                    neo, 'Gemini key', _keyValid ? 'Validated' : 'Not set'),
              ] else
                _summaryRow(neo, 'Processing', 'On your Companion server'),
              _summaryRow(neo, 'Art style', _artStyle.label),
              _summaryRow(neo, 'Spoiler protection', 'On'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(NeoTokens neo, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: neo.body(13, color: neo.muted))),
          Text(value, style: neo.display(13, weight: FontWeight.w500)),
        ]),
      );
}

class _Pips extends StatelessWidget {
  const _Pips({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Column(
      children: [
        Text(label, style: neo.mono(8)),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(right: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < count ? neo.ink : neo.tickoff,
                  border: neo.border(1),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
