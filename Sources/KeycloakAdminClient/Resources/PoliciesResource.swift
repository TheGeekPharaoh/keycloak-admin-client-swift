import AsyncHTTPClient
import NIOHTTP1

public struct PoliciesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(name: String? = nil, type: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [PolicyRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("name", name), ("type", type), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [PolicyRepresentation].self)
    }

    public func get(_ id: String) -> PolicyResource { PolicyResource(client: client, basePath: "\(basePath)/\(id)") }

    public func role() -> RolePoliciesResource { RolePoliciesResource(client: client, basePath: "\(basePath)/role") }

    public func user() -> UserPoliciesResource { UserPoliciesResource(client: client, basePath: "\(basePath)/user") }

    public func group() -> GroupPoliciesResource { GroupPoliciesResource(client: client, basePath: "\(basePath)/group") }

    public func aggregate() -> AggregatePoliciesResource { AggregatePoliciesResource(client: client, basePath: "\(basePath)/aggregate") }

    public func time() -> TimePoliciesResource { TimePoliciesResource(client: client, basePath: "\(basePath)/time") }
}

public struct PolicyResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> PolicyRepresentation { try await client.execute(.GET, path: basePath, as: PolicyRepresentation.self) }

    public func update(_ policy: PolicyRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: policy) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
