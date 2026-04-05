import Cocoa
import IOKit

// 触摸数据结构
struct MTTouch {
    let id: Int32
    var x: Double  // 触摸板绝对坐标 (0-1)
    var y: Double  // 触摸板绝对坐标 (0-1)
    var pressure: Double
    var state: Int32  // 0=未触摸, 1=触摸中
}

// 多点触控管理器 - 使用 IOKit 读取触摸板数据
class MultitouchManager {
    static let shared = MultitouchManager()
    
    private var runLoopSource: CFRunLoopSource?
    private var device: IOHIDDevice?
    private var callback: (([MTTouch]) -> Void)?
    
    // 当前活跃的触摸点
    private var activeTouches: [Int32: MTTouch] = [:]
    private let touchLock = NSLock()
    
    // 触摸板尺寸 (归一化)
    private let trackpadWidth: Double = 1.0
    private let trackpadHeight: Double = 1.0
    
    private init() {}
    
    func startTracking(callback: @escaping ([MTTouch]) -> Void) {
        self.callback = callback
        
        // 设置事件回调
        setupMultitouchDevice()
        
        print("[MultitouchManager] Started tracking")
    }
    
    func stopTracking() {
        callback = nil
        activeTouches.removeAll()
        
        print("[MultitouchManager] Stopped tracking")
    }
    
    func getActiveTouches() -> [MTTouch] {
        touchLock.lock()
        let touches = Array(activeTouches.values)
        touchLock.unlock()
        return touches
    }
    
    private func setupMultitouchDevice() {
        // 创建匹配字典来查找多点触摸设备
        let matchingDict = IOServiceMatching("AppleMultitouchDevice")
        
        // 获取服务
        let service = IOServiceGetMatchingService(kIOMainPortDefault, matchingDict)
        
        guard service != 0 else {
            print("[MultitouchManager] No multitouch device found, using fallback")
            setupFallbackTracking()
            return
        }
        
        // 由于 IOKit 的复杂性，这里使用简化的回调方式
        // 实际应用中需要更复杂的设置
        setupFallbackTracking()
    }
    
    // 使用 NSEvent 作为回退方案
    private func setupFallbackTracking() {
        // 通过 NSEvent 跟踪多点触摸
        // macOS 的触摸板事件会依次触发，每个手指产生独立事件
        NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged]) { [weak self] event in
            self?.processFallbackEvent(event)
            return event
        }
    }
    
    private func processFallbackEvent(_ event: NSEvent) {
        guard let callback = callback else { return }
        
        touchLock.lock()
        defer { touchLock.unlock() }
        
        // 获取所有触摸点
        if #available(macOS 10.12, *) {
            let touches = event.touches(matching: .touching, in: nil)
            
            // 清理旧的触摸点
            activeTouches.removeAll()
            
            // 添加新的触摸点
            var touchIndex: Int32 = 0
            for touch in touches {
                let pos = touch.normalizedPosition
                let mtTouch = MTouch(
                    id: touchIndex,
                    x: pos.x,
                    y: 1.0 - pos.y,  // 翻转Y轴
                    pressure: 0.5,  // 默认压力
                    state: 1
                )
                activeTouches[touchIndex] = mtTouch
                touchIndex += 1
            }
            
            // 如果没有触摸点但有鼠标拖动，添加鼠标位置
            if activeTouches.isEmpty && event.type == .leftMouseDragged {
                if let window = event.window {
                    let location = event.locationInWindow
                    let nx = location.x / window.frame.width
                    let ny = 1.0 - (location.y / window.frame.height)
                    
                    let mouseTouch = MTouch(
                        id: 0,
                        x: nx,
                        y: ny,
                        pressure: Double(event.pressure),
                        state: 1
                    )
                    activeTouches[0] = mouseTouch
                }
            }
            
            // 回调通知
            if !activeTouches.isEmpty {
                callback(Array(activeTouches.values))
            }
        }
    }
    
    // 更新触摸数据（从外部调用）
    func updateTouches(_ touches: [MTTouch]) {
        touchLock.lock()
        activeTouches.removeAll()
        for touch in touches {
            activeTouches[touch.id] = touch
        }
        touchLock.unlock()
        
        callback?(touches)
    }
}
