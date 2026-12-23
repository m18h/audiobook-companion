/// Mock-phase dev conveniences (compile-time).
library;

/// `--dart-define=MOCK_SIGNED_IN=true`: boot past connect/onboarding with
/// seeded settings and the Salt Cartographer mock dataset instead of a real
/// Audiobookshelf server.
const bool mockSignedIn = bool.fromEnvironment('MOCK_SIGNED_IN');

/// Playback is still the simulated ticker — surfacing it against real books
/// would be misleading, so the player UI (Resume buttons, mini player,
/// docked bar, Listen-from-here) only shows in the mock demo. Flip this to
/// `true` unconditionally when just_audio streaming lands.
const bool playbackEnabled = mockSignedIn;
