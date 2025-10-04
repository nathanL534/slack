import SwiftUI
import RealityKit
import Combine
import UIKit

struct GlobeView: UIViewRepresentable {
    let imageName: String   // e.g., "placeholder"

    func makeUIView(context: Context) -> ARView {
        let v = ARView(frame: .zero)
        v.cameraMode = .nonAR
        v.environment.background = .color(.black)

        // Load UIImage from Assets
        guard let uiImg = UIImage(named: imageName) else { return v }

        // Detect panorama (~2:1)
        let aspect = uiImg.size.width / max(1, uiImg.size.height)
        let isPano = abs(aspect - 2.0) < 0.15

        // Material (texture from CGImage)
        var mat = UnlitMaterial()
        if let cg = uiImg.cgImage,
           let tex = try? TextureResource.generate(from: cg, options: .init(semantic: .color)) {
            mat.color = .init(tint: .white, texture: .init(tex))
        } else {
            mat.color = .init(tint: .red) // fallback
        }

        if isPano {
            // --- Panorama: inside-out sphere ---
            let mesh = MeshResource.generateSphere(radius: 1.6)
            let sphere = ModelEntity(mesh: mesh, materials: [mat])
            sphere.scale.x = -1
            let anchor = AnchorEntity(world: .zero)
            anchor.addChild(sphere)
            v.scene.addAnchor(anchor)
        } else {
            // --- Normal photo: textured plane (keeps aspect) ---
            let width: Float  = 2.4
            let height: Float = Float(width) / Float(aspect)
            let plane = ModelEntity(mesh: .generatePlane(width: width, height: height),
                                    materials: [mat])
            plane.position = [0, 0, -2]
            let anchor = AnchorEntity(world: .zero)
            anchor.addChild(plane)
            v.scene.addAnchor(anchor)
        }

        // Camera at origin
        let cam = PerspectiveCamera()
        cam.position = [0, 0, 0]
        var camComp = cam.camera
        camComp.fieldOfViewInDegrees = isPano ? 75 : 60   // slightly narrower to reduce edge stretch
        cam.camera = camComp

        let camAnchor = AnchorEntity(world: .zero)
        camAnchor.addChild(cam)
        v.scene.addAnchor(camAnchor)

        // Hook up gestures
        context.coordinator.camera = cam
        v.addGestureRecognizer(UIPanGestureRecognizer(target: context.coordinator,
                                                      action: #selector(Coord.handlePan(_:))))
        v.addGestureRecognizer(UIPinchGestureRecognizer(target: context.coordinator,
                                                        action: #selector(Coord.handlePinch(_:))))
        return v
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    func makeCoordinator() -> Coord { Coord() }

    final class Coord: NSObject {
        weak var camera: PerspectiveCamera?

        private var yaw:   Float = 0         // rotation around Y
        private var pitch: Float = 0         // rotation around X
        private let yawLimit:   Float = .pi * 0.75      // ±135° → 270° total
        private let pitchLimit: Float = .pi / 2 * 0.95  // keep from flipping

        @objc func handlePan(_ gr: UIPanGestureRecognizer) {
            let t = gr.translation(in: gr.view)
            gr.setTranslation(.zero, in: gr.view)

            let s: Float = 0.005
            yaw   -= Float(t.x) * s
            pitch -= Float(t.y) * s

            // clamp
            yaw   = max(-yawLimit,   min(yawLimit,   yaw))
            pitch = max(-pitchLimit, min(pitchLimit, pitch))

            let qYaw   = simd_quatf(angle: yaw,   axis: [0, 1, 0])
            let qPitch = simd_quatf(angle: pitch, axis: [1, 0, 0])
            camera?.transform.rotation = qYaw * qPitch
        }

        @objc func handlePinch(_ gr: UIPinchGestureRecognizer) {
            guard var comp = camera?.camera else { return }
            let factor = Float(gr.scale); gr.scale = 1
            comp.fieldOfViewInDegrees = max(35, min(100, comp.fieldOfViewInDegrees / factor))
            camera?.camera = comp
        }
    }
}
