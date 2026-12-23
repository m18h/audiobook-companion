import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/secure_store.dart';

part 'token_controller.g.dart';

class AuthTokens {
  const AuthTokens({required this.access, this.refresh});

  final String access;
  final String? refresh;
}

@Riverpod(keepAlive: true)
SecureStore secureStore(Ref ref) => SecureStore();

/// Tokens loaded at bootstrap (ProviderScope override in main.dart);
/// null means "nothing stored".
@Riverpod(keepAlive: true)
AuthTokens? initialTokens(Ref ref) => null;

/// In-memory token state, mirrored to secure storage on every change.
/// All ABS requests read the access token from here.
@Riverpod(keepAlive: true)
class TokenController extends _$TokenController {
  @override
  AuthTokens? build() => ref.read(initialTokensProvider);

  Future<void> setTokens({required String access, String? refresh}) async {
    state = AuthTokens(access: access, refresh: refresh ?? state?.refresh);
    await ref
        .read(secureStoreProvider)
        .writeTokens(access: access, refresh: refresh);
  }

  Future<void> clear() async {
    state = null;
    await ref.read(secureStoreProvider).deleteTokens();
  }
}
