package com.nordveil.nordveil_vpn

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.nordveil.app/vpn"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "connect" -> throw NotImplementedError(
                        "Native Android VPN connect is not implemented. Integrate OpenVPN for Android or WireGuard SDK here."
                    )
                    "disconnect" -> throw NotImplementedError(
                        "Native Android VPN disconnect is not implemented. Integrate tunnel teardown here."
                    )
                    "getStatus" -> throw NotImplementedError(
                        "Native Android VPN status is not implemented. Return tunnel state from the native VPN engine here."
                    )
                    else -> result.notImplemented()
                }
            } catch (error: NotImplementedError) {
                result.error("UNIMPLEMENTED", error.message, null)
            } catch (error: Throwable) {
                result.error("NATIVE_VPN_ERROR", error.message, null)
            }
        }
    }
}
