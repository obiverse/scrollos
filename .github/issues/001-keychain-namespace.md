# [P1.1] Keychain Namespace

**Phase:** 1 - Foundation
**Priority:** Critical
**Labels:** `foundation`, `security`, `phase-1`

## Context

The Keychain Namespace provides sovereign key management through platform secure storage. It implements the 9S `Namespace` interface while delegating actual storage to iOS Keychain / Android Keystore.

This is the cryptographic foundation that enables civil computing — you own your keys, the platform protects them.

## Specification

### PIN → Key Architecture

```
PIN (user knows)
  │
  └──► Keychain lookup key: "scrollos:account:{pin_hash}"
           │
           └──► Master Key (32 bytes, stored encrypted in keychain)
                    │
                    └──► HKDF derivation for app-specific keys
```

### Namespace Paths

| Path | Purpose |
|------|---------|
| `/accounts` | List available accounts |
| `/accounts/{id}` | Account metadata (not keys) |
| `/session` | Current session info |
| `/keys/{purpose}` | Derived keys (vault, sync, identity) |

### Operations

- `read("/session")` → Current session or null
- `write("/session", {pin: "..."})` → Authenticate with PIN
- `list("/accounts")` → List account IDs
- `read("/keys/vault")` → Get HKDF-derived vault key

### Key Derivation

```dart
// Master key stored in keychain
final masterKey = keychain.read("scrollos:master:$accountId");

// Derive app-specific key
final vaultKey = hkdf(masterKey, info: "vault", length: 32);
final syncKey = hkdf(masterKey, info: "sync", length: 32);
```

## Acceptance Criteria

- [ ] `KeychainNamespace` implements `Namespace` interface
- [ ] PIN creates new account with generated master key
- [ ] PIN authenticates existing account
- [ ] Wrong PIN returns error (not null)
- [ ] Master key stored in platform keychain
- [ ] HKDF derives separate keys per purpose
- [ ] PIN change re-indexes without changing master key
- [ ] Multiple accounts supported (multiple PINs)
- [ ] Session expires after configurable timeout
- [ ] Tests cover all paths

## Technical Notes

### Dependencies
- `flutter_secure_storage` for keychain access
- `pointycastle` for HKDF implementation

### Security Considerations
- PIN is never stored, only hash for lookup
- Master key never leaves keychain unencrypted
- Derived keys are ephemeral (session-scoped)
- Failed attempts should rate-limit

## Files to Create

```
lib/
  src/
    keychain/
      keychain_namespace.dart
      key_derivation.dart
      session.dart
```

## Related

- [nine_s_dart Namespace interface](../nine_s_dart/lib/src/namespace/namespace.dart)
- [VISION.md - Security Model](../VISION.md)
