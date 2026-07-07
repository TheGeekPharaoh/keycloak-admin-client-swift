# Product: keycloak-admin-client-swift

A server-side Swift 6 library that ports the [Keycloak Admin Client](https://github.com/keycloak/keycloak-client) from Java to Swift. It provides a type-safe, async/await API for interacting with the Keycloak Admin REST API.

## Purpose

Enables Swift server-side applications to manage Keycloak resources programmatically — including realms, users, clients, roles, groups, identity providers, organizations, authorization policies, and more.

## Reference Implementation

The Java source being ported lives in `JavaSource/keycloak-client/`. All Swift functionality should be a faithful port of that client, following the translation mappings described in `gemini_prompt.txt`.

## Scope

Full coverage of the Keycloak Admin REST API surface, including:
- Realm management
- User & group management
- Client & client scope management
- Role management (realm and client roles)
- Identity provider management
- Authorization (policies, permissions, resources, scopes)
- Organization management
- Authentication flow management
- Token management & refresh
