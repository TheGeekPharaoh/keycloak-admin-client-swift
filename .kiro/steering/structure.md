# Project Structure

```
keycloak-admin-client-swift/
├── Package.swift                        # SPM manifest (Swift 6, single library target)
├── Package.resolved                     # Locked dependency versions
├── Sources/
│   └── keycloak-admin-client-swift/     # Main library target (currently empty — being built)
│       # Recommended file organization:
│       # ├── KeycloakClient.swift        # Central client + config struct (replaces KeycloakBuilder)
│       # ├── TokenManager.swift          # Token acquisition & refresh logic
│       # ├── Errors.swift                # KeycloakError enum, HTTP error decoding
│       # ├── Models/                     # Codable + Sendable DTO structs
│       # └── Resources/                  # Fluent resource struct wrappers (one file per resource)
├── Tests/
│   └── keycloak-admin-client-swiftTests/
│       └── keycloak_admin_client_swiftTests.swift  # Uses Swift Testing framework (@Test macros)
├── JavaSource/
│   └── keycloak-client/                 # Reference Java implementation (read-only, do not modify)
│       ├── admin-client/src/main/java/org/keycloak/admin/client/
│       │   ├── resource/                # ~70 Java resource interface files (the API surface to port)
│       │   ├── token/                   # Token management
│       │   └── Keycloak.java / KeycloakBuilder.java / Config.java
│       ├── client-common-synced/        # Shared DTOs/models used across the Java client
│       ├── authz-client/                # Authorization client
│       └── policy-enforcer/             # Policy enforcement
└── .kiro/
    └── steering/                        # AI assistant guidance files
```

## Key Structural Rules

- All Swift source files go under `Sources/keycloak-admin-client-swift/`
- Each major resource area (Users, Realms, Clients, etc.) should have its own file under `Resources/`
- DTOs/models go under `Models/` — one file per logical domain (e.g., `UserRepresentation.swift`, `RealmRepresentation.swift`)
- `JavaSource/` is reference-only — never modify Java files
- Tests use the **Swift Testing** framework (`import Testing`, `@Test` macros), not XCTest

## Java → Swift File Mapping

When porting a Java resource file, the target path follows this pattern:
- `JavaSource/.../resource/UsersResource.java` → `Sources/keycloak-admin-client-swift/Resources/UsersResource.swift`
- `JavaSource/.../representation/UserRepresentation.java` → `Sources/keycloak-admin-client-swift/Models/UserRepresentation.swift`
