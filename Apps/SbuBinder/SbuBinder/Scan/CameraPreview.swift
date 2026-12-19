import AVFoundation
import SwiftUI

/// What the camera sees, filling its frame, with the card it found outlined.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    var outline: CardOutline?

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) {
        view.show(outline, reduceMotion: context.environment.accessibilityReduceMotion)
    }
}
