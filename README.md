# keycloak-admin-client-swift

A server-side Swift 6 library for interacting with the [Keycloak](https://www.keycloak.org/) Admin REST API and Authorization Services. This is a faithful port of the [Keycloak Admin Client Java library](https://github.com/keycloak/keycloak) providing type-safe, async/await access to manage realms, users, clients, roles, groups, identity providers, organizations, and authorization policies.

## Features

- Full coverage of the Keycloak Admin REST API surface
- UMA 2.0 Authorization Client for resource servers and clients
- Swift 6 strict concurrency — no data races, no `@unchecked Sendable`
- Fluent resource chain API: `client.realm("master").users().get(id)`
- Automatic OAuth 2.0 token management with refresh and retry
- All DTOs as `Codable & Sendable` structs
- Single dependency: [AsyncHTTPClient](https://github.com/swift-server/async-http-client)

## Requirements

- **Swift 6.3** or later
- **macOS 14+** or **Linux** (server-side)
- A running [Keycloak](https://www.keycloak.org/) server (v25+ recommended)

## Installation

Add the package to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/TheGeekPharaoh/keycloak-admin-client-swift.git", from: "1.0.0")
]
```

Then add it as a dependency to your target:

```swift
.target(
    name: "MyApp",
    dependencies: [
        .product(name: "keycloak-admin-client-swift", package: "keycloak-admin-client-swift")
    ]
)
```

## Building

```bash
# Build the library
swift build

# Run tests
swift test

# Build for release
swift build -c release
```

## Usage

### Initialize the Client

```swift
import KeycloakAdminClient

let config = try KeycloakConfiguration(
    serverURL: "http://localhost:8080",
    realm: "master",
    clientId: "admin-cli",
    clientSecret: "my-secret",
    grantType: .clientCredentials
)

let client = KeycloakClient(configuration: config)
```

### List Security Realms

```swift
let realms = try await client.realms().findAll()

for realm in realms {
    print("Realm: \(realm.realm ?? "unknown") — enabled: \(realm.enabled ?? false)")
}
```

### Create a User in a Realm

```swift
let user = UserRepresentation(
    username: "jdoe",
    firstName: "John",
    lastName: "Doe",
    email: "jdoe@example.com",
    emailVerified: true,
    enabled: true
)

let userId = try await client.realm("my-realm").users().create(user)
print("Created user with ID: \(userId)")

// Set the user's password
let credential = CredentialRepresentation(
    type: "password",
    value: "SecurePassword123!",
    temporary: false
)
try await client.realm("my-realm").users().get(userId).resetPassword(credential)
```

### Get User Details

```swift
let user = try await client.realm("my-realm").users().get(userId).toRepresentation()

print("Username: \(user.username ?? "")")
print("Email: \(user.email ?? "")")
print("First name: \(user.firstName ?? "")")
print("Last name: \(user.lastName ?? "")")
print("Enabled: \(user.enabled ?? false)")
print("Created: \(user.createdTimestamp ?? 0)")
```

### Search for Users

```swift
let results = try await client.realm("my-realm").users().search(
    username: "jdoe",
    exact: true
)

for user in results {
    print("\(user.id ?? "") — \(user.username ?? "")")
}
```

### Shutdown

Always shut down the client when done to release HTTP connections:

```swift
try await client.shutdown()
```

## Authorization Client (UMA 2.0)

The library also includes an authorization client for resource servers participating in UMA flows:

```swift
import KeycloakAdminClient

let authzConfig = AuthzClientConfiguration(
    authServerUrl: "http://localhost:8080",
    realm: "my-realm",
    clientId: "my-resource-server",
    clientSecret: "resource-server-secret"
)

let authzClient = try await AuthzClient(configuration: authzConfig)

// Register a protected resource
let protection = await authzClient.protection()
let resource = ResourceRepresentation(
    name: "My Protected Resource",
    uris: ["/api/documents/*"],
    type: "urn:my-app:resources:document"
)
let created = try await protection.resource().create(resource)

// Request an RPT (Requesting Party Token)
let authz = await authzClient.authorization()
let response = try await authz.authorize(
    AuthorizationRequest(ticket: permissionTicket)
)
print("RPT: \(response.token ?? "")")

try await authzClient.shutdown()
```

## License

This project is licensed under the [Apache License 2.0](LICENSE).

## AI Disclosure

This project was generated using AWS Kiro to perform the Java-to-Swift port.  All generated code was reviewed and tested by humans.