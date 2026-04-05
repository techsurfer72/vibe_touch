import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
    override func awakeFromNib() {
        // 使用自定义的 FlutterViewController
        let flutterViewController = TrackpadFlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)
        
        // 设置窗口不接受调整大小，使用固定尺寸
        self.minSize = NSSize(width: 580, height: 520)
        self.maxSize = NSSize(width: 580, height: 520)
        
        // 设置窗口标题（使用空格替代下划线）
        self.title = "Trackpad Pressure Heatmap"
        self.titleVisibility = .visible
        self.titlebarAppearsTransparent = false
        
        // 隐藏标题栏的下划线装饰（macOS 样式）
        if let button = self.standardWindowButton(.zoomButton) {
            button.isHidden = false
        }
        
        // 注册本地插件
        TrackpadPressurePlugin.register(with: flutterViewController.registrar(forPlugin: "TrackpadPressurePlugin"))
        
        RegisterGeneratedPlugins(registry: flutterViewController)
        
        super.awakeFromNib()
    }
}
