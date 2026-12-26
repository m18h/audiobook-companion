// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// bookId → [kDownloadWanted] or [kDownloadDone].

@ProviderFor(downloads)
final downloadsProvider = DownloadsProvider._();

/// bookId → [kDownloadWanted] or [kDownloadDone].

final class DownloadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          Stream<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $StreamProvider<Map<String, String>> {
  /// bookId → [kDownloadWanted] or [kDownloadDone].
  DownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, String>> create(Ref ref) {
    return downloads(ref);
  }
}

String _$downloadsHash() => r'6e8068fb26a0cffdd96b368a177fbdafd62f25d6';

/// Books and bytes downloaded for offline listening.

@ProviderFor(downloadedSize)
final downloadedSizeProvider = DownloadedSizeProvider._();

/// Books and bytes downloaded for offline listening.

final class DownloadedSizeProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int books, int bytes})>,
          ({int books, int bytes}),
          Stream<({int books, int bytes})>
        >
    with
        $FutureModifier<({int books, int bytes})>,
        $StreamProvider<({int books, int bytes})> {
  /// Books and bytes downloaded for offline listening.
  DownloadedSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadedSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadedSizeHash();

  @$internal
  @override
  $StreamProviderElement<({int books, int bytes})> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<({int books, int bytes})> create(Ref ref) {
    return downloadedSize(ref);
  }
}

String _$downloadedSizeHash() => r'cf6020f1cc5cd67e02286f1b02a73553482917d4';

/// Downloads books for offline listening, one at a time. The state is the
/// running download's progress; which books are wanted lives in the database,
/// so an interrupted download continues where it stopped.
///
/// Uses the app's own HTTP client rather than a system download service: those
/// write the request headers, and so the access token, to plain storage.

@ProviderFor(DownloadController)
final downloadControllerProvider = DownloadControllerProvider._();

/// Downloads books for offline listening, one at a time. The state is the
/// running download's progress; which books are wanted lives in the database,
/// so an interrupted download continues where it stopped.
///
/// Uses the app's own HTTP client rather than a system download service: those
/// write the request headers, and so the access token, to plain storage.
final class DownloadControllerProvider
    extends
        $NotifierProvider<
          DownloadController,
          ({String bookId, double progress})?
        > {
  /// Downloads books for offline listening, one at a time. The state is the
  /// running download's progress; which books are wanted lives in the database,
  /// so an interrupted download continues where it stopped.
  ///
  /// Uses the app's own HTTP client rather than a system download service: those
  /// write the request headers, and so the access token, to plain storage.
  DownloadControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadControllerHash();

  @$internal
  @override
  DownloadController create() => DownloadController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({String bookId, double progress})? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({String bookId, double progress})?>(
        value,
      ),
    );
  }
}

String _$downloadControllerHash() =>
    r'd998047536dd7e787f956f6bf28d9bf85bd5a867';

/// Downloads books for offline listening, one at a time. The state is the
/// running download's progress; which books are wanted lives in the database,
/// so an interrupted download continues where it stopped.
///
/// Uses the app's own HTTP client rather than a system download service: those
/// write the request headers, and so the access token, to plain storage.

abstract class _$DownloadController
    extends $Notifier<({String bookId, double progress})?> {
  ({String bookId, double progress})? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({String bookId, double progress})?,
              ({String bookId, double progress})?
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({String bookId, double progress})?,
                ({String bookId, double progress})?
              >,
              ({String bookId, double progress})?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
