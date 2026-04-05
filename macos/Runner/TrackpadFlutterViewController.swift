import Cocoa
import FlutterMacOS

class TrackpadFlutterViewController: FlutterViewController {
    
    // 当前压力值
    private var currentPressure: Double = 0.0
    // 标记是否接收到过压力事件
    private var hasReceivedPressureEvent: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // 启用触摸事件支持
        self.view.wantsRestingTouches = true
    }
    
    // MARK: - 压力事件处理
    
    override func pressureChange(with event: NSEvent) {
        super.pressureChange(with: event)
        
        // 获取压力值：0.0 ~ 1.0
        let pressure = Double(event.pressure)
        hasReceivedPressureEvent = true
        
        // 过滤掉微小的变化，减少不必要的数据发送
        if abs(pressure - currentPressure) > 0.01 {
            currentPressure = pressure
            TrackpadPressurePlugin.shared?.updatePressure(pressure)
        }
    }
    
    // MARK: - 多点触摸处理
    
    override func touchesBegan(with event: NSEvent) {
        super.touchesBegan(with: event)
        if #available(macOS 10.12, *) {
            // 触摸开始时，如果有压力值则使用，否则默认为 0
            handleTouchEvent(event, pressure: currentPressure)
        }
    }
    
    override func touchesMoved(with event: NSEvent) {
        super.touchesMoved(with: event)
        if #available(macOS 10.12, *) {
            handleTouchEvent(event, pressure: currentPressure)
        }
    }
    
    override func touchesEnded(with event: NSEvent) {
        super.touchesEnded(with: event)
        if #available(macOS 10.12, *) {
            handleTouchEvent(event, pressure: 0.0)
            // 触摸结束后重置压力值
            currentPressure = 0.0
            hasReceivedPressureEvent = false
        }
    }
    
    override func touchesCancelled(with event: NSEvent) {
        super.touchesCancelled(with: event)
        if #available(macOS 10.12, *) {
            handleTouchEvent(event, pressure: 0.0)
            currentPressure = 0.0
            hasReceivedPressureEvent = false
        }
    }
    
    @available(macOS 10.12, *)
    private func handleTouchEvent(_ event: NSEvent, pressure: Double) {
        // 获取所有触摸点
        let touches = event.touches(matching: .touching, in: nil)
        
        // 如果有压力事件，使用实际压力值；否则使用传入的值
        let effectivePressure = hasReceivedPressureEvent ? currentPressure : pressure
        
        // 传递给插件
        TrackpadPressurePlugin.shared?.updateTouches(Array(touches), pressure: effectivePressure)
    }
}
