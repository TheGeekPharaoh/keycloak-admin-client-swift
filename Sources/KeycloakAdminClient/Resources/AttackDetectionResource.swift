import AsyncHTTPClient
import NIOHTTP1

public struct AttackDetectionResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func bruteForceUserStatus(_ userId: String) async throws -> [String: String] { try await client.execute(.GET, path: "\(basePath)/users/\(userId)", as: [String: String].self) }

    public func clearBruteForceForUser(_ userId: String) async throws { try await client.executeVoid(.DELETE, path: "\(basePath)/users/\(userId)") }

    public func clearAllBruteForce() async throws { try await client.executeVoid(.DELETE, path: "\(basePath)/users") }
}
