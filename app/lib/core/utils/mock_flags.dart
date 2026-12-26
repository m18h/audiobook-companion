/// Mock-phase dev conveniences (compile-time).
library;

/// `--dart-define=MOCK_SIGNED_IN=true`: boot past connect/onboarding with
/// seeded settings and the Salt Cartographer mock dataset instead of a real
/// Audiobookshelf server.
const bool mockSignedIn = bool.fromEnvironment('MOCK_SIGNED_IN');
