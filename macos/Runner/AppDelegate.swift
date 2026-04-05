import Cocoa
import FlutterMacOS

// MARK: - Touch Data
struct TouchData {
    let id: Int
    var x: Double  // 触摸板归一化坐标 (0-1)
    var y: Double
    var pressure: Double
    var timestamp: Date
}

// MARK: - Trackpad Pressure Plugin
public class TrackpadPressurePlugin: NSObject, FlutterPlugin {
    static var shared: TrackpadPressurePlugin?
    
    private var pressureStreamHandler: PressureStreamHandler?
    
    // 触摸状态跟踪
    private var activeTouches: [Int: TouchData] = [:]
    private var touchLock = NSLock()
    private var currentPressure: Double = 0.0  // 当前压力值，从压力事件获取
    
    // 触摸板物理尺寸 (mm)
    private let physicalWidth: Double = 120.0
    private let physicalHeight: Double = 80.0
    
    // 像素尺寸
    private let pixelWidth: Double = 450.0
    private let pixelHeight: Double = 300.0
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "trackpad_pressure", binaryMessenger: registrar.messenger)
        let instance = TrackpadPressurePlugin()
        shared = instance
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        let eventChannel = FlutterEventChannel(name: "trackpad_pressure_stream", binaryMessenger: registrar.messenger)
        instance.pressureStreamHandler = PressureStreamHandler()
        eventChannel.setStreamHandler(instance.pressureStreamHandler)
        
        print("[TrackpadPlugin] Registered")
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
        result([
            "width": pixelWidth,
            "height": pixelHeight,
            "physicalWidth": physicalWidth,
            "physicalHeight": physicalHeight,
            "supportsPressure": true
        ])
    }
    
    private func startTracking(result: @escaping FlutterResult) {
        print("[TrackpadPlugin] Starting tracking")
        activeTouches.removeAll()
        currentPressure = 0.0
        
        // 启动定时器定期发送数据 (60fps)
        Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            self?.sendTouchData()
        }
        
        result(true)
    }
    
    private func stopTracking(result: @escaping FlutterResult) {
        activeTouches.removeAll()
        currentPressure = 0.0
        result(true)
    }
    
    // 更新压力值（从 pressureChange 事件）
    func updatePressure(_ pressure: Double) {
        touchLock.lock()
        currentPressure = pressure
        // 更新所有活跃触摸点的压力值
        for (id, var touch) in activeTouches {
            touch = TouchData(
                id: touch.id,
                x: touch.x,
                y: touch.y,
                pressure: pressure,
                timestamp: touch.timestamp
            )
            activeTouches[id] = touch
        }
        touchLock.unlock()
        
        print("[TrackpadPlugin] Pressure updated: \(String(format: "%.3f", pressure))")
    }
    
    // 从 ViewController 接收触摸更新
    func updateTouches(_ touches: [NSTouch], pressure: Double) {
        guard #available(macOS 10.12, *) else { return }
        
        touchLock.lock()
        defer { touchLock.unlock() }
        
        let timestamp = Date()
        var currentIds: Set<Int> = []
        
        for touch in touches {
            let id = touch.identity.hash
            currentIds.insert(id)
            
            let pos = touch.normalizedPosition
            // NSTouch normalizedPosition:
            // x: 0.0 (左) ~ 1.0 (右)
            // y: 0.0 (顶) ~ 1.0 (底)
            // 翻转Y轴，使原点在左下角，符合UI坐标系
            let nx = pos.x
            let ny = 1.0 - pos.y
            
            let touchData = TouchData(
                id: id,
                x: nx,
                y: ny,
                pressure: pressure,
                timestamp: timestamp
            )
            
            activeTouches[id] = touchData
        }
        
        // 移除已结束的触摸点
        let endedIds = Set(activeTouches.keys).subtracting(currentIds)
        for id in endedIds {
            activeTouches.removeValue(forKey: id)
        }
        
        // 更新当前压力值
        currentPressure = pressure
        
        if !touches.isEmpty || !endedIds.isEmpty {
            print("[TrackpadPlugin] Active touches: \(activeTouches.count), Pressure: \(String(format: "%.3f", pressure))")
        }
    }
    
    private func sendTouchData() {
        touchLock.lock()
        let touches = Array(activeTouches.values)
        let pressure = currentPressure
        touchLock.unlock()
        
        // 构建触摸数据数组
        var touchArray: [[String: Any]] = []
        for touch in touches.sorted(by: { $0.id < $1.id }) {
            touchArray.append([
                "id": touch.id,
                "nx": touch.x,          // 归一化X坐标 (0-1)
                "ny": touch.y,          // 归一化Y坐标 (0-1)
                "pressure": touch.pressure
            ])
        }
        
        let data: [String: Any] = [
            "touches": touchArray,
            "touchCount": touches.count,
            "pressure": pressure
        ]
        
        pressureStreamHandler?.sendEvent(data)
    }
}

// MARK: - Pressure Stream Handler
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
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(event)
        }
    }
}

// MARK: - App Delegate
@main
class AppDelegate: FlutterAppDelegate {
    override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
    
    override func applicationDidFinishLaunching(_ aNotification: Notification) {
        // 插件通过 GeneratedPluginRegistrant 自动注册
        super.applicationDidFinishLaunching(aNotification)
    }
}
