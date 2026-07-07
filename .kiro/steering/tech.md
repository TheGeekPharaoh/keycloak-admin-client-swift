# Tech Stack

## Language & Runtime
- **Swift 6** with strict concurrency (`swiftLanguageModes: [.v6]`)
- **Swift tools version**: 6.3
- Targets server-side use only (no Apple platform frameworks)

## Dependencies
- **AsyncHTTPClient** (`swift-server/async-http-client` ~1.34.0) — primary HTTP transport, replaces JAX-RS/RESTEasy
- Transitive dependencies include: SwiftNIO, swift-crypto, swift-certificates, swift-log, swift-nio-ssl

## Key Conventions

### Networking
- Use `AsyncHTTPClient.HTTPClient` for all HTTP requests
- Map JAX-RS endpoints to `HTTPClient.Request` objects
- All network calls must be `async throws`
- Non-2xx responses must be caught and decoded into a Swift `Error` enum (capture Keycloak error payloads)

### Concurrency
- All code must satisfy Swift 6 strict concurrency checks — no data races, no `@unchecked Sendable` shortcuts
- Use `async/await` exclusively; no completion handlers or Combine
- Pass client state via immutable, thread-safe structs

### Data Models (DTOs)
- Translate Java POJOs with Jackson annotations to Swift `Codable` structs
- Mark all DTOs explicitly as `Sendable`
- Use `CodingKeys` only when property names can't be handled by a `convertFromSnakeCase` decoder strategy or camelCase matching
- Prefer `JSONDecoder` with `.convertFromSnakeCase` key decoding strategy

### API Design
- Convert Java's `KeycloakBuilder` fluent builder to a lightweight Swift config struct + central client
- Model the Java resource chain (e.g., `keycloak.realms().realm("id").users()`) as lightweight **stack-allocated Swift structs** that hold an immutable reference to the shared client context
- Use Swift protocols in place of Java abstract classes/interfaces where appropriate
- Follow Swift-DocC (`///`) comment style, adapted from existing JavaDoc

## Common Commands

```bash
# Build the package
swift build

# Run tests
swift test

# Clean build artifacts
swift package clean

# Resolve/update dependencies
swift package resolve
swift package update

# Generate Xcode project (optional)
swift package generate-xcodeproj
```
