import CarPlay
import UIKit

/// Point d'entrée CarPlay (déclaré dans Info.plist, rôle `CPTemplateApplicationSceneSessionRoleApplication`).
///
/// Nécessite l'entitlement `com.apple.developer.carplay-fueling`, à demander à Apple
/// pour une installation sur un vrai iPhone (le simulateur CarPlay fonctionne sans).
final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var controller: CarPlayStationsController?

    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                  didConnect interfaceController: CPInterfaceController) {
        Task { @MainActor in
            let controller = CarPlayStationsController(
                interfaceController: interfaceController,
                scene: templateApplicationScene,
                model: .shared
            )
            self.controller = controller
            controller.start()
        }
    }

    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                  didDisconnectInterfaceController interfaceController: CPInterfaceController) {
        controller = nil
    }
}
