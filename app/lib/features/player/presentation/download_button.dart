import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/toast.dart';
import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../application/download_controller.dart';
import '../data/media_repository.dart';

/// Keep a book on this device for listening without a connection.
class DownloadButton extends ConsumerWidget {
  const DownloadButton({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final status = ref.watch(
        downloadsProvider.select((d) => d.value?[bookId] ?? kDownloadNone));
    final progress = ref.watch(downloadControllerProvider
        .select((d) => d?.bookId == bookId ? d!.progress : null));
    final controller = ref.read(downloadControllerProvider.notifier);
    final done = status == kDownloadDone;
    final wanted = status == kDownloadWanted;
    return Semantics(
      button: true,
      label: done
          ? 'Downloaded. Remove download'
          : !wanted
              ? 'Download for offline listening'
              : progress == null
                  ? 'Waiting to download. Cancel'
                  : 'Downloading, ${(progress * 100).round()} percent. Cancel',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          if (done) {
            _confirmRemove(context, controller);
          } else if (wanted) {
            controller.remove(bookId);
            ref
                .read(toastControllerProvider.notifier)
                .show('Download cancelled');
          } else {
            controller.start(bookId);
          }
        },
        child: Container(
          width: 50,
          height: 46,
          decoration: BoxDecoration(
            color: done ? neo.accent : neo.card,
            borderRadius: BorderRadius.circular(12),
            border: neo.border(),
            boxShadow: neo.shadowDown(3),
          ),
          alignment: Alignment.center,
          child: progress != null
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 32,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 3,
                        color: neo.accent,
                        backgroundColor: neo.tickoff,
                      ),
                    ),
                    Text('${(progress * 100).round()}',
                        style: neo.mono(9, color: neo.ink)),
                  ],
                )
              : Icon(
                  done
                      ? Icons.download_done
                      : wanted
                          ? Icons.schedule
                          : Icons.download_outlined,
                  color: done ? neo.inv : neo.ink,
                  size: 24,
                ),
        ),
      ),
    );
  }

  void _confirmRemove(BuildContext context, DownloadController controller) {
    final neo = context.neo;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: neo.card,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: neo.ink, width: 1.5),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Remove download?',
                  style: neo.display(18, weight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(
                  'Frees the space. Your place in the book stays, and it still '
                  'plays while you’re connected.',
                  style: neo.body(13, color: neo.muted)),
              const SizedBox(height: 16),
              NeoButton(
                label: 'Remove',
                onTap: () {
                  Navigator.pop(sheet);
                  controller.remove(bookId);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
