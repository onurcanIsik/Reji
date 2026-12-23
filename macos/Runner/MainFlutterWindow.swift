import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  // Keep in sync with RejiSize.minContent.
  private let minContent = NSSize(width: 1180, height: 728)

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.contentMinSize = minContent
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }

  // AppKit applies the minimum only while the user drags an edge.
  override func setFrame(_ frameRect: NSRect, display flag: Bool) {
    let minFrame = self.frameRect(forContentRect: NSRect(origin: .zero, size: minContent)).size
    var frame = frameRect
    frame.size.width = max(frame.width, minFrame.width)
    frame.size.height = max(frame.height, minFrame.height)
    frame.origin.y = frameRect.maxY - frame.height
    super.setFrame(frame, display: flag)
  }
}
