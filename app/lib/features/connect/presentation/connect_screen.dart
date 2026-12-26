import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/brand_mark.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../application/connect_service.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final _url = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String? _error;
  bool _connecting = false;

  @override
  void dispose() {
    _url.dispose();
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final url = _url.text.trim();
    final user = _user.text.trim();
    if (url.isEmpty) {
      setState(() => _error = 'Enter your server address.');
      return;
    }
    if (user.isEmpty) {
      setState(() => _error = 'Enter your username.');
      return;
    }

    final String baseUrl;
    try {
      baseUrl = normalizeServerUrl(url);
    } on AbsApiException catch (e) {
      setState(() => _error = e.message);
      return;
    }

    // Plain HTTP requires an explicit, deliberate opt-in (MASVS-NETWORK-1).
    if (baseUrl.startsWith('http://')) {
      final allowed = await _confirmInsecure();
      if (allowed != true) return;
    }
    if (!mounted) return;

    setState(() {
      _error = null;
      _connecting = true;
    });
    try {
      await ref.read(connectServiceProvider).connect(
            rawUrl: baseUrl,
            username: user,
            password: _pass.text,
          );
      // Success flips settings.connected → the router redirects.
    } on AbsApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (e.kind) {
          AbsFailureKind.unauthorized => 'Wrong username or password.',
          AbsFailureKind.tls =>
            'Secure connection failed — check the server certificate.',
          AbsFailureKind.network =>
            'Can’t reach the server. Check the address and your network.',
          AbsFailureKind.notFound =>
            'That doesn’t look like a Companion or Audiobookshelf server.',
          AbsFailureKind.server =>
            'The server is up, but Audiobookshelf isn’t answering.',
          _ => 'Connection failed: ${e.message}',
        };
      });
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  Future<bool?> _confirmInsecure() {
    final neo = context.neo;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: neo.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: neo.ink, width: 1.5),
        ),
        title: Text('Connect without encryption?',
            style: neo.display(18, weight: FontWeight.w600)),
        content: Text(
          'This address uses plain http://. Your password and audio will '
          'travel unencrypted — only do this on a trusted local network.',
          style: neo.body(13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: neo.body(14)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Connect insecurely',
                style: neo.body(14,
                    weight: FontWeight.w600, color: neo.danger)),
          ),
        ],
      ),
    );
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
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 64),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BrandWordmark(fontSize: 26),
                          const SizedBox(height: 4),
                          Text('FOR AUDIOBOOKSHELF',
                              style: neo.mono(9, letterSpacing: 1.4)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: HalftonePanel(tilt: -1, label: 'cover collage'),
                  ),
                  const SizedBox(height: 24),
                  Text('See the story you’re hearing.',
                      style: neo.display(29, weight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(
                    'Connect to your Companion server and sign in with your '
                    'Audiobookshelf account. Every book gets a transcript, a '
                    'cast of characters and illustrated chapters.',
                    style: neo.body(14, color: neo.muted, height: 1.45),
                  ),
                  const SizedBox(height: 24),
                  NeoCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Field(
                          label: 'Companion server URL',
                          controller: _url,
                          hint: 'https://companion.example.com',
                          keyboardType: TextInputType.url,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                                child: _Field(
                                    label: 'User',
                                    controller: _user,
                                    hint: 'username')),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _Field(
                                    label: 'Password',
                                    controller: _pass,
                                    hint: '••••••••',
                                    obscure: true)),
                          ],
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(_error!,
                              style: neo.body(13, color: neo.danger)),
                        ],
                        const SizedBox(height: 16),
                        NeoButton(
                          label: _connecting ? 'Connecting…' : 'Connect server',
                          expand: true,
                          onTap: _connecting ? null : _connect,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'No Companion server? Enter your Audiobookshelf address '
                    'instead and books are processed on this device.',
                    style: neo.body(11, color: neo.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: neo.mono(9)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          autocorrect: false,
          onChanged: onChanged,
          style: neo.body(14),
          decoration: InputDecoration(
            hintText: hint,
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
      ],
    );
  }
}
