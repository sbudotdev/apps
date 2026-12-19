import AVFoundation
import SbuKit
import SwiftUI
import UIKit

/// A view whose layer is the camera's preview, with a line drawn around the card found in it.
final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    // swiftlint:disable:next force_cast
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }

    private let outlineLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        outlineLayer.fillColor = nil
        outlineLayer.lineWidth = 3
        outlineLayer.lineJoin = .round
        outlineLayer.opacity = 0
        layer.addSublayer(outlineLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func layoutSubviews() {
        super.layoutSubviews()
        outlineLayer.frame = bounds
    }

    /// Draws around the card, following it from frame to frame; hides the line when there is none.
    func show(_ outline: CardOutline?, reduceMotion: Bool) {
        CATransaction.begin()
        // The line glides between frames on the short beat; with Reduce Motion it jumps.
        CATransaction.setDisableActions(reduceMotion)
        CATransaction.setAnimationDuration(SbuTheme.motionShort)
        outlineLayer.strokeColor = UIColor(SbuTheme.paper).resolvedColor(with: traitCollection).cgColor
        if let outline {
            let corners = outline.captureDevicePoints.map { previewLayer.layerPointConverted(fromCaptureDevicePoint: $0) }
            let path = CGMutablePath()
            path.addLines(between: corners)
            path.closeSubpath()
            outlineLayer.path = path
            outlineLayer.opacity = 1
        } else {
            outlineLayer.opacity = 0
        }
        CATransaction.commit()
    }
}
