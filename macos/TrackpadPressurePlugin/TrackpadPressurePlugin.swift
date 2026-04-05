import Cocoa
import FlutterMacOS

public class TrackpadPressurePlugin: NSObject, FlutterPlugin {
    private var eventMonitor: Any?
    private var pressureStreamHandler: PressureStreamHandler?
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "trackpad_pressure", binaryMessenger: registrar.messenger)
        let instance = TrackpadPressurePlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        // Event channel for pressure stream
        let eventChannel = FlutterEventChannel(name: "trackpad_pressure_stream", binaryMessenger: registrar.messenger)
        instance.pressureStreamHandler = PressureStreamHandler()
        eventChannel.setStreamHandler(instance.pressureStreamHandler)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getTrackpadInfo":
            getTrackpadInfo(result: result)
        case "startTracking":
            startTracking(result: result)
        case "stopTracking":
            stopTracking(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func getTrackpadInfo(result: @escaping FlutterResult) {
        // MacBook 内置触摸板物理尺寸 (毫米)
        let trackpadWidth: Double = 120.0  // mm
        let trackpadHeight: Double = 80.0  // mm
        
        // 获取屏幕 DPI 计算像素尺寸
        let screen = NSScreen.main!
        let dpi = screen.backingScaleFactor * 72.0
        let widthPx = (trackpadWidth / 25.4) * dpi
        let heightPx = (trackpadHeight / 25.4) * dpi
        
        result([
            "width": widthPx,
            "height": heightPx,
            "physicalWidth": trackpadWidth,
            "physicalHeight": trackpadHeight,
            "supportsPressure": true
        ])
    }
    
    private func startTracking(result: @escaping FlutterResult) {
        // 监听触摸板压力和位置事件
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.pressure, .tabletPoint, .mouseMoved]) { [weak self] event in
            self?.handleEvent(event)
            return event
        }
        result(true)
    }
    
    private func stopTracking(result: @escaping FlutterResult) {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        result(true)
    }
    
    private func handleEvent(_ event: NSEvent) {
        var data: [String: Any] = [:]
        
        // 获取压力值 (0.0 - 1.0)
        data["pressure"] = event.pressure
        
        // 获取触摸阶段
        data["stage"] = event.stage
        
        // 获取位置 (相对于窗口)
        if let window = event.window {
            let location = event.locationInWindow
            data["x"] = location.x
            data["y"] = location.y
        }
        
        // 获取触摸点信息
        if #available(macOS 10.12, *) {
            let touches = event.touches(matching: .touching, in: nil)
            var touchData: [[String: Any]] = []
            for touch in touches {
                touchData.append([
                    "id": touch.identity.hash,
                    "nx": touch.normalizedPosition.x,
                    // 翻转 Y 轴：macOS 原点在左下，Flutter UI 原点在左上
                    "ny": 1.0 - touch.normalizedPosition.y,
                    "pressure": event.pressure
                ])
            }
            data["touches"] = touchData
        }
        
        pressureStreamHandler?.sendEvent(data)
    }
}

class PressureStreamHandler: NSObject, FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }
    
    func sendEvent(_ event: [String: Any]) {
        eventSink?(event)
    }
}
