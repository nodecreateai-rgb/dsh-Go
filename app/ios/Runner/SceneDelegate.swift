import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    StartupWatch.shared.arm((scene as? UIWindowScene)?.windows.first)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts where context.url.isFileURL {
      if IOSPhoneLink.shared.stageIncomingPairingURL(context.url) {
        return
      }
    }
    super.scene(scene, openURLContexts: URLContexts)
  }
}
