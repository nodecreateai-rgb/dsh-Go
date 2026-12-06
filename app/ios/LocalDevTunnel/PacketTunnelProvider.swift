import Foundation
import NetworkExtension

/// Lightweight embedded local loopback tunnel for iOS 17–27 CoreDevice RSD (10.7.0.1).
/// Never intercepts internet traffic: includeAllNetworks is false, excludeLocalNetworks is true,
/// and only the single host route 10.7.0.1/32 is configured for on-device developer services.
final class PacketTunnelProvider: NEPacketTunnelProvider {
  override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
    let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "10.7.0.1")
    settings.mtu = 1500

    let ipv4 = NEIPv4Settings(addresses: ["10.7.0.0"], subnetMasks: ["255.255.255.255"])
    // Explicit /32 host route for iOS 26.4+/27 compatibility without hijacking general routes.
    let peerRoute = NEIPv4Route(destinationAddress: "10.7.0.1", subnetMask: "255.255.255.255")
    peerRoute.gatewayAddress = "10.7.0.0"
    ipv4.includedRoutes = [peerRoute]
    ipv4.excludedRoutes = [NEIPv4Route.default()]
    settings.ipv4Settings = ipv4

    setTunnelNetworkSettings(settings) { [weak self] error in
      if let error {
        completionHandler(error)
        return
      }
      self?.drainPackets()
      completionHandler(nil)
    }
  }

  override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
    completionHandler()
  }

  private func drainPackets() {
    packetFlow.readPackets { [weak self] _, _ in
      self?.drainPackets()
    }
  }
}
