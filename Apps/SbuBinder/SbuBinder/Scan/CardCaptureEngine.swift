import AVFoundation
import CoreImage

/// The camera session that hands frames to the identifier, one at a time: a frame arrives only when
/// the last one has been dealt with, so a slow identification never queues up stale pictures.
// ponytail: @unchecked Sendable because every mutable property is touched only on `queue`.
nonisolated final class CardCaptureEngine: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let session = AVCaptureSession()
    private let onFrame: @Sendable (CIImage) -> Void
    private let queue = DispatchQueue(label: "dev.sbu.binder.capture")
    private let output = AVCaptureVideoDataOutput()
    private var input: AVCaptureDeviceInput?
    private var isBusy = false

    /// - Parameter onFrame: Called on the capture queue; call `ready()` when done with the frame.
    init(onFrame: @escaping @Sendable (CIImage) -> Void) {
        self.onFrame = onFrame
        super.init()
    }

    /// Starts the back camera; `false` when there is none.
    func start() async -> Bool {
        await withCheckedContinuation { done in
            queue.async {
                let started = self.configure()
                if started, !self.session.isRunning { self.session.startRunning() }
                self.isBusy = false
                done.resume(returning: started)
            }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

    /// The last frame is dealt with: the next one can come.
    func ready() {
        queue.async { self.isBusy = false }
    }

    func setTorch(_ isOn: Bool) {
        queue.async {
            guard let device = self.input?.device, device.hasTorch, (try? device.lockForConfiguration()) != nil else { return }
            device.torchMode = isOn ? .on : .off
            device.unlockForConfiguration()
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard !isBusy, let pixels = sampleBuffer.imageBuffer else { return }
        isBusy = true
        onFrame(CIImage(cvPixelBuffer: pixels))
    }

    private func configure() -> Bool {
        if input != nil { return true }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let newInput = try? AVCaptureDeviceInput(device: device) else { return false }
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        // The identifying line is tiny: 4K gives it about 40 px of height when the card fills the frame.
        session.sessionPreset = session.canSetSessionPreset(.hd4K3840x2160) ? .hd4K3840x2160 : .hd1920x1080
        guard session.canAddInput(newInput), session.canAddOutput(output) else { return false }
        session.addInput(newInput)
        input = newInput
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.setSampleBufferDelegate(self, queue: queue)
        session.addOutput(output)
        if (try? device.lockForConfiguration()) != nil {
            if device.isFocusModeSupported(.continuousAutoFocus) { device.focusMode = .continuousAutoFocus }
            if device.isAutoFocusRangeRestrictionSupported { device.autoFocusRangeRestriction = .near }
            device.unlockForConfiguration()
        }
        return true
    }
}
