# Third-party work in this repository

| What | Where | License |
|---|---|---|
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) v1.9.2, compiled | `app/ios/WhisperMetal/whisper.xcframework`, `app/android/app/src/main/jniLibs/arm64-v8a/libcompanion_whisper.so` | [MIT](whisper.cpp-MIT.txt) |
| [Fredoka](https://github.com/hafontia/Fredoka-One) | `app/assets/fonts/Fredoka-*.ttf` | [OFL 1.1](Fredoka-OFL.txt) |
| [Geist](https://github.com/vercel/geist-font) | `app/assets/fonts/Geist-*.ttf` | [OFL 1.1](Geist-OFL.txt) |
| [IBM Plex Mono](https://github.com/IBM/plex) | `app/assets/fonts/IBMPlexMono-Medium.ttf` | [OFL 1.1](IBMPlexMono-OFL.txt) |

`third_party/` holds git submodules, which carry their own licenses. Dart and Go
dependencies are downloaded at build time and keep theirs too.
