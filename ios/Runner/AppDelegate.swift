import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let channelName = "com.nordveil.app/vpn"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerVpnChannel(binaryMessenger: engineBridge.binaryMessenger)
  }

  private func registerVpnChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: binaryMessenger
    )

    channel.setMethodCallHandler { call, result in
      do {
        switch call.method {
        case "connect":
          throw NativeVpnUnimplementedError(
            "Native iOS VPN connect is not implemented. Add NetworkExtension or WireGuardKit integration here."
          )
        case "disconnect":
          throw NativeVpnUnimplementedError(
            "Native iOS VPN disconnect is not implemented. Add tunnel teardown here."
          )
        case "getStatus":
          throw NativeVpnUnimplementedError(
            "Native iOS VPN status is not implemented. Return NETunnelProviderManager state here."
          )
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch let error as NativeVpnUnimplementedError {
        result(
          FlutterError(
            code: "UNIMPLEMENTED",
            message: error.message,
            details: nil
          )
        )
      } catch {
        result(
          FlutterError(
            code: "NATIVE_VPN_ERROR",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }
  }
}

private struct NativeVpnUnimplementedError: Error {
  let message: String

  init(_ message: String) {
    self.message = message
  }
}
