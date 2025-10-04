
import CoreMotion
import simd

final class GyroLook: ObservableObject {
  private let mm = CMMotionManager()
  @Published var q = simd_quatf(angle: 0, axis: [0,1,0])

  func start() {
    guard mm.isDeviceMotionAvailable else { return }
    mm.deviceMotionUpdateInterval = 1/60
    mm.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { [weak self] m, _ in
      guard let a = m?.attitude.quaternion else { return }
      self?.q = simd_quatf(ix: .init(a.x), iy: .init(a.y), iz: .init(a.z), r: .init(a.w))
    }
  }
  func stop() { mm.stopDeviceMotionUpdates() }
}
