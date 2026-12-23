import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/design_system/neo_tokens.dart';

part 'toast.g.dart';

/// App-wide unlock toasts ("✦ New character: …"), 2.4 s auto-dismiss.
@Riverpod(keepAlive: true)
class ToastController extends _$ToastController {
  Timer? _timer;
  final List<String> _queue = [];

  @override
  String? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String message) {
    _queue.add(message);
    if (state == null) _next();
  }

  void _next() {
    _timer?.cancel();
    if (_queue.isEmpty) {
      state = null;
      return;
    }
    state = _queue.removeAt(0);
    _timer = Timer(const Duration(milliseconds: 2400), _next);
  }
}

/// Top-of-screen toast pill; mount once above the router.
class ToastOverlay extends ConsumerWidget {
  const ToastOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(toastControllerProvider);
    final neo = context.neo;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    // The overlay sits outside the router's Material tree — without this,
    // Text falls back to the no-Material debug style (yellow underline).
    return Material(
      type: MaterialType.transparency,
      child: IgnorePointer(
        child: AnimatedSwitcher(
        duration: Duration(milliseconds: reduceMotion ? 0 : 180),
        transitionBuilder: (child, anim) => reduceMotion
            ? FadeTransition(opacity: anim, child: child)
            : SlideTransition(
                position: Tween(begin: const Offset(0, -0.4), end: Offset.zero)
                    .animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
        child: message == null
            ? const SizedBox.shrink()
            : SafeArea(
                key: ValueKey(message),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: neo.ink,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: neo.bg, width: 1.5),
                      boxShadow: [
                        BoxShadow(color: neo.ink.withValues(alpha: 0.35),
                            offset: const Offset(2, 2)),
                      ],
                    ),
                    child: Text(
                      '✦  $message',
                      style: neo.display(14,
                          weight: FontWeight.w500, color: neo.bg),
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
