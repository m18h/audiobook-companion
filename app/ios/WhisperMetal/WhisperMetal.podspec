Pod::Spec.new do |s|
  s.name             = 'WhisperMetal'
  s.version          = '1.9.2'
  s.summary          = 'whisper.cpp with Metal for Audiobook Companion (prebuilt xcframework + C shim).'
  s.description      = 'Vendored whisper.cpp v1.9.2 dynamic framework (Metal enabled) plus a small C shim exposed to Dart FFI.'
  s.homepage         = 'https://github.com/ggml-org/whisper.cpp'
  s.license          = { :type => 'MIT' }
  s.author           = { 'ggml-org' => 'https://github.com/ggml-org' }
  s.source           = { :path => '.' }
  s.platform         = :ios, '15.6'
  s.source_files     = 'Sources/*.{c,m}'
  s.vendored_frameworks = 'whisper.xcframework'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    # Keep the shim's wm_* symbols visible for DynamicLibrary lookup.
    'GCC_SYMBOLS_PRIVATE_EXTERN' => 'NO',
    # Link the vendored dynamic framework into the shim framework.
    'OTHER_LDFLAGS' => '$(inherited) -framework whisper',
  }
end
