import AsyncHTTPClient
import NIOHTTP1

public struct RolePoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ policy: RolePolicyRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: policy) }
}

public struct UserPoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ policy: UserPolicyRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: policy) }
}

public struct GroupPoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ policy: GroupPolicyRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: policy) }
}

public struct AggregatePoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ policy: AggregatePolicyRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: policy) }
}

public struct TimePoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ policy: TimePolicyRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: policy) }
}
