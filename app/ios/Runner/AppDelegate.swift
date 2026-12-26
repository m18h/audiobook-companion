import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var processingActivity: NSObjectProtocol?
  private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProcessingBoost")!
    let channel = FlutterMethodChannel(
      name: "companion/processing_boost",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return result(nil) }
      switch call.method {
      case "start":
        DispatchQueue.main.async {
          // Keep the screen on and opt out of system throttling while
          // whisper transcription runs in the foreground.
          UIApplication.shared.isIdleTimerDisabled = true
          if self.processingActivity == nil {
            self.processingActivity = ProcessInfo.processInfo.beginActivity(
              options: [.userInitiated, .idleSystemSleepDisabled],
              reason: "Audiobook processing"
            )
          }
          // Grace period so a brief app switch doesn't kill an in-flight
          // chapter mid-transcription.
          if self.backgroundTask == .invalid {
            self.backgroundTask = UIApplication.shared.beginBackgroundTask(
              withName: "companion.processing"
            ) { [weak self] in
              self?.endBackgroundTask()
            }
          }
        }
        result(nil)
      case "stop":
        DispatchQueue.main.async {
          UIApplication.shared.isIdleTimerDisabled = false
          if let activity = self.processingActivity {
            ProcessInfo.processInfo.endActivity(activity)
            self.processingActivity = nil
          }
          self.endBackgroundTask()
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func endBackgroundTask() {
    if backgroundTask != .invalid {
      UIApplication.shared.endBackgroundTask(backgroundTask)
      backgroundTask = .invalid
    }
  }
}
