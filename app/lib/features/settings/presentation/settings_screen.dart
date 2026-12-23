import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../app/toast.dart';
import '../../../core/abs/abs_api.dart' show normalizeServerUrl;
import '../../../core/abs/token_controller.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/diorama/diorama_api.dart';
import '../../ai/gemini_api.dart';
import '../../connect/application/connect_service.dart';
import '../../library/application/library_providers.dart';
import '../../pipeline/application/pipeline_service.dart';
import '../../pipeline/application/server_sync.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final bookCount = ref.watch(allBooksProvider).value?.length ?? 0;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 32.0 : 16.0;
    // Switching cloud/local mid-run is only allowed while the queue is
    // paused (or idle): the engine router re-reads this per chapter, so a
    // flip while paused takes effect on the next chapter after resume.
    final pipelineBusy = ref.watch(pipelineActivityProvider) != null &&
        !ref.watch(pipelinePausedProvider);

    final sections = <Widget>[
      // Server
      _Section(
        title: 'SERVER',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration:
                      BoxDecoration(color: neo.good, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(settings.serverUrl ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: neo.display(14, weight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
                'Signed in as ${settings.username ?? '—'} · $bookCount books',
                style: neo.body(12, color: neo.muted)),
            if (settings.allowInsecureHttp) ...[
              const SizedBox(height: 6),
              Text('⚠ Unencrypted http connection',
                  style: neo.mono(9, color: neo.danger)),
            ],
            const SizedBox(height: 12),
            NeoButton(
              label: 'Sign out',
              style: NeoButtonStyle.outline,
              onTap: () => ref.read(connectServiceProvider).signOut(),
            ),
          ],
        ),
      ),
      // Diorama server
      _Section(
        title: 'DIORAMA SERVER',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _KvRow(
              label: settings.dioramaServerUrl ?? 'Not connected',
              value: settings.dioramaServerUrl == null
                  ? 'Books process on this device.'
                  : switch (ref.watch(
                      serverSyncProvider.select((s) => s.reachable))) {
                      true => 'Books process on your server.',
                      false =>
                        'Unreachable — new books fall back to this device.',
                      null => 'Connecting…',
                    },
              action: settings.dioramaServerUrl == null ? 'Add' : 'Remove',
              onAction: () async {
                if (settings.dioramaServerUrl == null) {
                  await showDioramaServerDialog(context, ref);
                } else {
                  controller.setDioramaServerUrl(null);
                  // In-flight server books could never settle now — drop
                  // them so they can be processed on this device.
                  await ref.read(appDatabaseProvider).forgetActiveServerBooks();
                  ref
                      .read(toastControllerProvider.notifier)
                      .show('Diorama server removed');
                }
              },
            ),
            if (settings.dioramaServerUrl?.startsWith('http://') ?? false) ...[
              const SizedBox(height: 6),
              Text('⚠ Unencrypted http connection',
                  style: neo.mono(9, color: neo.danger)),
            ],
          ],
        ),
      ),
      // Companion
      _Section(
        title: 'COMPANION',
        child: Column(
          children: [
            _ToggleRow(
              title: 'Spoiler protection',
              subtitle:
                  'Hide characters, places and chapters you haven’t heard yet.',
              value: settings.spoilerProtection,
              onChanged: controller.setSpoilerProtection,
            ),
            const SizedBox(height: 14),
            _ToggleRow(
              title: 'Only process while charging',
              subtitle: 'Transcription and drawing pause on battery.',
              value: settings.processOnlyWhileCharging,
              onChanged: controller.setProcessOnlyWhileCharging,
            ),
            const SizedBox(height: 14),
            _ToggleRow(
              title: 'Download on Wi-Fi only',
              subtitle: 'Audio and models wait for Wi-Fi.',
              value: settings.downloadOnWifiOnly,
              onChanged: controller.setDownloadOnWifiOnly,
            ),
            const SizedBox(height: 14),
            _ToggleRow(
              title: 'Cloud transcription',
              subtitle: pipelineBusy
                  ? 'Pause the queue to change this.'
                  : 'Non-GPU devices transcribe via your Gemini key '
                      '(uploads audio).',
              value: settings.cloudTranscription,
              locked: pipelineBusy,
              onLockedTap: () => ref
                  .read(toastControllerProvider.notifier)
                  .show('Pause processing on the Queue screen first'),
              onChanged: (v) {
                controller.setCloudTranscription(v);
                ref.read(toastControllerProvider.notifier).show(v
                    ? 'Next chapters transcribe in the cloud'
                    : 'Next chapters transcribe on this device');
              },
            ),
            const SizedBox(height: 16),
            _KvRow(
              label: 'Gemini API key',
              value: settings.geminiKeySet ? '••••••  Set' : 'Not set',
              action: settings.geminiKeySet ? 'Remove' : 'Add',
              onAction: () async {
                if (settings.geminiKeySet) {
                  await ref.read(secureStoreProvider).deleteGeminiKey();
                  controller.setGeminiKeySet(false);
                  ref
                      .read(toastControllerProvider.notifier)
                      .show('Gemini key removed');
                } else {
                  await showGeminiKeyDialog(context, ref);
                }
              },
            ),
            const SizedBox(height: 10),
            _KvRow(
              label: 'Speech model',
              value: settings.speechModel == null
                  ? 'Not chosen'
                  : '${settings.speechModel!.label} · ${settings.speechModel!.size}',
              action: 'Change',
              onAction: () => _showModelSheet(context, ref),
            ),
          ],
        ),
      ),
      // Art style
      _Section(
        title: 'ART STYLE',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoSegmented<ArtStyle>(
              options: ArtStyle.values,
              labelOf: (s) => s.label,
              selected: settings.artStyle,
              onChanged: controller.setArtStyle,
            ),
            const SizedBox(height: 8),
            Text('Applies to newly processed books.',
                style: neo.body(11, color: neo.muted)),
          ],
        ),
      ),
      // Playback
      _Section(
        title: 'PLAYBACK',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Skip amount', style: neo.display(14, weight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('How far the back and forward buttons jump.',
                style: neo.body(11, color: neo.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final s in AppSettings.skipOptions)
                  NeoChip(
                    label: '${s}s',
                    selected: settings.skipSeconds == s,
                    onTap: () => controller.setSkipSeconds(s),
                  ),
              ],
            ),
          ],
        ),
      ),
      // Appearance
      _Section(
        title: 'APPEARANCE',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoSegmented<ThemePref>(
              options: ThemePref.values,
              labelOf: (t) => switch (t) {
                ThemePref.light => 'Light',
                ThemePref.dark => 'Dark',
                ThemePref.system => 'System',
              },
              selected: settings.themePref,
              onChanged: controller.setThemePref,
            ),
            const SizedBox(height: 16),
            Text('Accent', style: neo.display(14, weight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final a in NeoAccent.all)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Semantics(
                      button: true,
                      selected: settings.accentName == a.name,
                      label: 'Accent ${a.name}',
                      child: GestureDetector(
                        onTap: () => controller.setAccentName(a.name),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: a.base,
                            shape: BoxShape.circle,
                            border: neo.border(),
                            boxShadow: settings.accentName == a.name
                                ? [
                                    BoxShadow(
                                        color: neo.card,
                                        spreadRadius: 3),
                                    BoxShadow(
                                        color: neo.ink,
                                        spreadRadius: 5),
                                  ]
                                : null,
                          ),
                          child: settings.accentName == a.name
                              ? Icon(Icons.check,
                                  size: 17, color: Colors.white)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(settings.accentName, style: neo.body(12, color: neo.muted)),
          ],
        ),
      ),
      // Storage
      _Section(
        title: 'SAVED ON THIS DEVICE',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('3.2 GB', style: neo.display(22, weight: FontWeight.w700)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    Expanded(
                        flex: 22, child: Container(color: neo.ink)),
                    Expanded(
                        flex: 46, child: Container(color: neo.accent)),
                    Expanded(
                        flex: 32, child: Container(color: neo.tickoff)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('■ Models 0.7 GB   ■ Art 1.5 GB   ■ Transcripts 1.0 GB',
                style: neo.mono(9)),
          ],
        ),
      ),
      // About
      _Section(
        title: 'ABOUT',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Diorama 0.1.0', style: neo.body(13)),
            const SizedBox(height: 6),
            Text(
              'Your audio and transcripts never leave this device. Entity '
              'extraction and art use your own Gemini key.',
              style: neo.body(11, color: neo.muted, height: 1.4),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 16, pad, 0),
              sliver: SliverToBoxAdapter(
                child: Text('Settings',
                    style: neo.display(26, weight: FontWeight.w700)),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 16, pad, 140),
              sliver: wide
                  // Two content-sized columns — a fixed-extent grid clips
                  // cards as their content grows.
                  ? SliverToBoxAdapter(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final half in [0, 1]) ...[
                            if (half == 1) const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                children: [
                                  for (var i = half;
                                      i < sections.length;
                                      i += 2)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: 16),
                                      child: sections[i],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildListDelegate([
                        for (final s in sections)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: s),
                      ]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showModelSheet(BuildContext context, WidgetRef ref) async {
  final neo = context.neo;
  final chosen = await showModalBottomSheet<SpeechModelTier>(
    context: context,
    backgroundColor: neo.card,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      side: BorderSide(color: neo.ink, width: 1.5),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Speech model',
                style: neo.display(18, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Downloads on first use during processing.',
                style: neo.body(12, color: neo.muted)),
            const SizedBox(height: 12),
            for (final tier in SpeechModelTier.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${tier.label} · ${tier.size}',
                    style: neo.display(15, weight: FontWeight.w500)),
                subtitle: Text(tier.note, style: neo.body(11, color: neo.muted)),
                onTap: () => Navigator.pop(sheetContext, tier),
              ),
          ],
        ),
      ),
    ),
  );
  if (chosen != null) {
    ref.read(settingsControllerProvider.notifier).setSpeechModel(chosen);
  }
}

/// Enter + probe a Diorama server address. Plain http needs a second,
/// explicit confirmation (the ABS token travels to this server).
Future<void> showDioramaServerDialog(BuildContext context, WidgetRef ref) async {
  final neo = context.neo;
  final controller = TextEditingController();
  var checking = false;
  var httpConfirmed = false;
  String? error;
  final saved = await showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) {
        Future<void> submit() async {
          final String url;
          try {
            url = normalizeServerUrl(controller.text);
          } catch (_) {
            setState(() => error = 'Enter an http:// or https:// address.');
            return;
          }
          if (url.startsWith('http://') && !httpConfirmed) {
            setState(() {
              httpConfirmed = true;
              error = 'This address is unencrypted: your Audiobookshelf '
                  'sign-in travels in plain text on your network. Tap '
                  'again to connect anyway.';
            });
            return;
          }
          setState(() {
            checking = true;
            error = null;
          });
          try {
            await DioramaApi.probe(url);
            if (dialogContext.mounted) Navigator.pop(dialogContext, url);
          } catch (_) {
            if (!dialogContext.mounted) return;
            setState(() {
              checking = false;
              error = 'No Diorama server answered at that address. '
                  'Plain-http servers need an explicit http:// prefix.';
            });
          }
        }

        return AlertDialog(
          backgroundColor: neo.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: neo.ink, width: 1.5),
          ),
          title: Text('Diorama server',
              style: neo.display(18, weight: FontWeight.w600)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                autocorrect: false,
                keyboardType: TextInputType.url,
                onChanged: (_) => httpConfirmed = false,
                style: neo.body(14),
                decoration: InputDecoration(
                  hintText: 'diorama.home.lan:8484',
                  hintStyle: neo.body(14, color: neo.muted),
                  isDense: true,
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
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: neo.body(12, color: neo.danger)),
              ],
              const SizedBox(height: 8),
              Text(
                'Runs next to Audiobookshelf and does the transcription and '
                'Gemini work. Signs in with your Audiobookshelf account.',
                style: neo.body(11, color: neo.muted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel', style: neo.body(14)),
            ),
            TextButton(
              onPressed: checking ? null : submit,
              child: Text(checking ? 'Checking…' : 'Connect',
                  style: neo.body(14, weight: FontWeight.w600)),
            ),
          ],
        );
      },
    ),
  );
  controller.dispose();
  if (saved == null) return;
  // Route gone — now flip settings (starts the server sync).
  ref.read(settingsControllerProvider.notifier).setDioramaServerUrl(saved);
  ref.read(toastControllerProvider.notifier).show('Diorama server connected');
}

/// Paste + validate + store a Gemini API key. Returns true when saved.
Future<bool> showGeminiKeyDialog(BuildContext context, WidgetRef ref) async {
  final neo = context.neo;
  final controller = TextEditingController();
  var validating = false;
  String? error;
  final validatedKey = await showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        backgroundColor: neo.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: neo.ink, width: 1.5),
        ),
        title: Text('Gemini API key',
            style: neo.display(18, weight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              autocorrect: false,
              style: neo.body(14),
              decoration: InputDecoration(
                hintText: 'AIza…  (paste your key)',
                hintStyle: neo.body(14, color: neo.muted),
                isDense: true,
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
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: neo.body(12, color: neo.danger)),
            ],
            const SizedBox(height: 8),
            Text(
              'Stored securely on this device. Only transcript text is ever '
              'sent to it.',
              style: neo.body(11, color: neo.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: neo.body(14)),
          ),
          TextButton(
            onPressed: validating
                ? null
                : () async {
                    final key = controller.text.trim();
                    if (key.isEmpty) return;
                    setState(() {
                      validating = true;
                      error = null;
                    });
                    try {
                      final ok =
                          await ref.read(geminiApiProvider).validateKey(key);
                      if (!dialogContext.mounted) return;
                      if (!ok) {
                        setState(() {
                          validating = false;
                          error = 'That key was rejected by Gemini.';
                        });
                        return;
                      }
                      // Close FIRST; persisting + flipping settings happens
                      // after the route is gone (the settings change kicks
                      // the pipeline + rebuilds screens — doing that while
                      // the dialog tears down trips the framework's
                      // InheritedElement dependents assertion).
                      Navigator.pop(dialogContext, key);
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      setState(() {
                        validating = false;
                        error = 'Couldn’t reach Gemini — check your network.';
                      });
                    }
                  },
            child: Text(validating ? 'Checking…' : 'Validate & save',
                style: neo.body(14, weight: FontWeight.w600)),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  if (validatedKey == null) return false;
  // Route is fully gone — now persist and flip the flag (this releases
  // waiting extraction jobs and rebuilds listeners safely).
  await ref.read(secureStoreProvider).writeGeminiKey(validatedKey);
  ref.read(settingsControllerProvider.notifier).setGeminiKeySet(true);
  ref.read(toastControllerProvider.notifier).show('Gemini key saved');
  return true;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return NeoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: neo.mono(9)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.locked = false,
    this.onLockedTap,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Dimmed, taps go to [onLockedTap] instead of flipping the value.
  final bool locked;
  final VoidCallback? onLockedTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: neo.display(14, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(subtitle, style: neo.body(11, color: neo.muted)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (locked)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onLockedTap,
            child: Opacity(
              opacity: 0.4,
              child: IgnorePointer(
                child: NeoToggle(value: value, onChanged: (_) {}),
              ),
            ),
          )
        else
          NeoToggle(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    required this.action,
    required this.onAction,
  });

  final String label;
  final String value;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: neo.display(14, weight: FontWeight.w500)),
              Text(value, style: neo.body(11, color: neo.muted)),
            ],
          ),
        ),
        GestureDetector(
          onTap: onAction,
          child: Text(action,
              style: neo.display(13,
                  weight: FontWeight.w500, color: neo.accentText)),
        ),
      ],
    );
  }
}
