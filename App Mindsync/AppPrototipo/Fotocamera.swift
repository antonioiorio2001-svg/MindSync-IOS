import SwiftUI
import AVFoundation

// MARK: - WRAPPER SWIFTUI
struct CameraScreen: UIViewControllerRepresentable {
    var onImageCaptured: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraViewController()
        controller.onImageCaptured = onImageCaptured
        return controller
    }
    
    func updateUIViewController(_ uiViewController: CameraViewController, context: Context) {}
}

// MARK: - CONTROLLER FOTOCAMERA REALE
class CameraViewController: UIViewController {
    var onImageCaptured: ((UIImage) -> Void)?
    
    // Sessione e Device
    private let captureSession = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private let photoOutput = AVCapturePhotoOutput()
    
    // Stati
    private var currentCameraPosition: AVCaptureDevice.Position = .back
    private var flashMode: AVCaptureDevice.FlashMode = .auto
    private var currentZoomFactor: CGFloat = 1.0
    private let maxZoomFactor: CGFloat = 10.0 // LIMITE ZOOM 10x
    
    // UI Elements
    private let shutterButton = UIButton()
    private let closeButton = UIButton()
    private let flipButton = UIButton()
    private let flashButton = UIButton()
    private let zoomLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        checkPermissions()
        setupUI()
        setupPinchGesture()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
        if let connection = previewLayer?.connection, connection.isVideoOrientationSupported {
            connection.videoOrientation = .portrait
        }
    }
    
    // MARK: - SETUP CAMERA
    private func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: setupCamera()
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video) { granted in if granted { DispatchQueue.main.async { self.setupCamera() } } }
        default: return
        }
    }
    
    private func setupCamera() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo
        
        captureSession.inputs.forEach { captureSession.removeInput($0) }
        
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: currentCameraPosition),
              let videoDeviceInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(videoDeviceInput) else { return }
        captureSession.addInput(videoDeviceInput)
        
        if captureSession.outputs.isEmpty {
            if captureSession.canAddOutput(photoOutput) { captureSession.addOutput(photoOutput) }
        }
        
        captureSession.commitConfiguration()
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.startRunning()
        }
        
        if previewLayer == nil {
            let preview = AVCaptureVideoPreviewLayer(session: captureSession)
            preview.videoGravity = .resizeAspectFill
            preview.frame = view.bounds
            view.layer.insertSublayer(preview, at: 0)
            previewLayer = preview
        }
    }
    
    // MARK: - FUNZIONI UTENTE
    @objc private func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = flashMode
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    @objc private func flipCamera() {
        currentCameraPosition = (currentCameraPosition == .back) ? .front : .back
        UIView.transition(with: view, duration: 0.4, options: .transitionFlipFromLeft, animations: nil)
        setupCamera()
        currentZoomFactor = 1.0
        zoomLabel.text = "1x"
        zoomLabel.alpha = 0
    }
    
    @objc private func toggleFlash() {
        switch flashMode {
        case .auto:
            flashMode = .on; flashButton.setImage(UIImage(systemName: "bolt.fill"), for: .normal); flashButton.tintColor = .yellow
        case .on:
            flashMode = .off; flashButton.setImage(UIImage(systemName: "bolt.slash.fill"), for: .normal); flashButton.tintColor = .white
        case .off:
            flashMode = .auto; flashButton.setImage(UIImage(systemName: "bolt.badge.a.fill"), for: .normal); flashButton.tintColor = .white
        @unknown default: break
        }
    }
    
    // MARK: - ZOOM GESTURE (LIMITATA A 10x)
    private func setupPinchGesture() {
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        view.addGestureRecognizer(pinch)
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let device = (captureSession.inputs.first as? AVCaptureDeviceInput)?.device else { return }
        
        if gesture.state == .began { gesture.scale = currentZoomFactor }
        
        // Calcola il nuovo fattore, limitandolo tra 1.0 e maxZoomFactor (10.0)
        // Usiamo anche device.activeFormat.videoMaxZoomFactor per sicurezza hardware
        let hardwareLimit = device.activeFormat.videoMaxZoomFactor
        let newScaleFactor = min(max(gesture.scale, 1.0), min(maxZoomFactor, hardwareLimit))
        
        if gesture.state == .changed {
            do {
                try device.lockForConfiguration()
                device.videoZoomFactor = newScaleFactor
                device.unlockForConfiguration()
                
                zoomLabel.text = String(format: "%.1fx", newScaleFactor)
                zoomLabel.alpha = 1
            } catch { print("Zoom error: \(error)") }
        }
        
        if gesture.state == .ended {
            currentZoomFactor = newScaleFactor
            UIView.animate(withDuration: 0.5, delay: 1.0, options: [], animations: { self.zoomLabel.alpha = 0 })
        }
    }
    
    @objc private func closeCamera() { dismiss(animated: true) }
    
    // MARK: - UI SETUP
    private func setupUI() {
        shutterButton.frame = CGRect(x: 0, y: 0, width: 80, height: 80)
        shutterButton.layer.cornerRadius = 40; shutterButton.layer.borderWidth = 6; shutterButton.layer.borderColor = UIColor.white.cgColor
        shutterButton.backgroundColor = UIColor.white.withAlphaComponent(0.5)
        
        closeButton.setImage(UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)), for: .normal)
        closeButton.tintColor = .white; closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.3); closeButton.layer.cornerRadius = 22
        
        flipButton.setImage(UIImage(systemName: "arrow.triangle.2.circlepath", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
        flipButton.tintColor = .white; flipButton.backgroundColor = UIColor.black.withAlphaComponent(0.3); flipButton.layer.cornerRadius = 25
        
        flashButton.setImage(UIImage(systemName: "bolt.badge.a.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
        flashButton.tintColor = .white; flashButton.backgroundColor = UIColor.black.withAlphaComponent(0.3); flashButton.layer.cornerRadius = 22
        
        zoomLabel.text = "1.0x"; zoomLabel.textColor = .yellow; zoomLabel.font = .boldSystemFont(ofSize: 20)
        zoomLabel.backgroundColor = .black.withAlphaComponent(0.5); zoomLabel.layer.cornerRadius = 8; zoomLabel.clipsToBounds = true
        zoomLabel.textAlignment = .center; zoomLabel.alpha = 0
        
        [shutterButton, closeButton, flipButton, flashButton, zoomLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false; view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            shutterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor), shutterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40), shutterButton.widthAnchor.constraint(equalToConstant: 80), shutterButton.heightAnchor.constraint(equalToConstant: 80),
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16), closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20), closeButton.widthAnchor.constraint(equalToConstant: 44), closeButton.heightAnchor.constraint(equalToConstant: 44),
            flashButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16), flashButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20), flashButton.widthAnchor.constraint(equalToConstant: 44), flashButton.heightAnchor.constraint(equalToConstant: 44),
            flipButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor), flipButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40), flipButton.widthAnchor.constraint(equalToConstant: 50), flipButton.heightAnchor.constraint(equalToConstant: 50),
            zoomLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor), zoomLabel.bottomAnchor.constraint(equalTo: shutterButton.topAnchor, constant: -20), zoomLabel.widthAnchor.constraint(equalToConstant: 60), zoomLabel.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        shutterButton.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)
        closeButton.addTarget(self, action: #selector(closeCamera), for: .touchUpInside)
        flipButton.addTarget(self, action: #selector(flipCamera), for: .touchUpInside)
        flashButton.addTarget(self, action: #selector(toggleFlash), for: .touchUpInside)
    }
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(), let image = UIImage(data: imageData) else { return }
        captureSession.stopRunning()
        var finalImage = image
        if currentCameraPosition == .front {
            if let cgImage = image.cgImage { finalImage = UIImage(cgImage: cgImage, scale: image.scale, orientation: .leftMirrored) }
        }
        onImageCaptured?(finalImage)
        dismiss(animated: true)
    }
}

