# [P3] Auth Flow

**Phase:** 3 - Auth Flow
**Priority:** High
**Labels:** `auth`, `security`, `phase-3`

## Context

Authentication in ScrollOS is civil — you own your keys, no third party involved. This issue covers the complete auth flow from guest to authenticated user.

## Specification

### Auth States

```
┌─────────────┐     Create Account    ┌──────────────┐
│   GUEST     │ ─────────────────────►│ ONBOARDING   │
│  (no keys)  │                       │ (generating) │
└─────────────┘                       └──────────────┘
      │                                      │
      │ Restore Account                      │ Complete
      ▼                                      ▼
┌─────────────┐     Enter PIN         ┌──────────────┐
│  RESTORE    │ ─────────────────────►│ AUTHENTICATED│
│ (mnemonic)  │                       │  (session)   │
└─────────────┘                       └──────────────┘
      ▲                                      │
      │              Timeout/Lock            │
      │         ┌──────────────┐             │
      └─────────│   LOCKED     │◄────────────┘
                │ (PIN needed) │
                └──────────────┘
```

### Session Scroll

```json
{
  "key": "/identity/session",
  "type": "identity/session@v1",
  "metadata": {
    "kingdom": "security",
    "class": "session"
  },
  "data": {
    "accountId": "acc_abc123",
    "authenticatedAt": 1705312800000,
    "expiresAt": 1705316400000,
    "state": "active"
  }
}
```

### Account Scroll

```json
{
  "key": "/identity/accounts/acc_abc123",
  "type": "identity/account@v1",
  "data": {
    "id": "acc_abc123",
    "name": "Default",
    "createdAt": 1705312800000,
    "nostrPubkey": "npub1...",
    "settings": {
      "timeout": 300000,
      "lockTimeout": 60000
    }
  }
}
```

### Auth Screens (Block-Based)

#### Boot Screen

```json
{
  "key": "/ui/screens/boot",
  "type": "ui/screen@v1",
  "data": {
    "block": "condition",
    "when": {"path": "/identity/session", "op": "exists"},
    "then": {"ref": "/ui/screens/home"},
    "else": {"ref": "/ui/screens/welcome"}
  }
}
```

#### Welcome Screen

```json
{
  "key": "/ui/screens/welcome",
  "type": "ui/screen@v1",
  "data": {
    "block": "stack",
    "direction": "vertical",
    "align": "center",
    "justify": "center",
    "padding": {"all": "xl"},
    "children": [
      {"block": "image", "src": "asset:logo", "width": 120},
      {"block": "space", "height": "xl"},
      {"block": "text", "content": "ScrollOS", "style": "heading.large"},
      {"block": "text", "content": "Civil Computing", "style": "body.large"},
      {"block": "space", "flex": 1},
      {
        "block": "action",
        "label": "Create Account",
        "style": "primary",
        "emit": {"path": "/ui/nav/push", "data": {"screen": "/ui/screens/create-pin"}}
      },
      {"block": "space", "height": "md"},
      {
        "block": "action",
        "label": "Restore Account",
        "style": "secondary",
        "emit": {"path": "/ui/nav/push", "data": {"screen": "/ui/screens/restore"}}
      }
    ]
  }
}
```

#### PIN Entry Screen

```json
{
  "key": "/ui/screens/create-pin",
  "type": "ui/screen@v1",
  "data": {
    "block": "stack",
    "direction": "vertical",
    "padding": {"all": "xl"},
    "children": [
      {"block": "text", "content": "Create PIN", "style": "heading.medium"},
      {"block": "text", "content": "This PIN protects your account", "style": "body"},
      {"block": "space", "height": "xl"},
      {
        "block": "input",
        "bind": "/ui/auth/pin",
        "type": "password",
        "label": "Enter 6-digit PIN",
        "validation": {"pattern": "^\\d{6}$"}
      },
      {"block": "space", "height": "md"},
      {
        "block": "input",
        "bind": "/ui/auth/pinConfirm",
        "type": "password",
        "label": "Confirm PIN"
      },
      {"block": "space", "flex": 1},
      {
        "block": "action",
        "label": "Continue",
        "style": "primary",
        "emit": {"path": "/identity/actions/create", "data": {}},
        "disabled": {"when": "/ui/auth/valid", "equals": false}
      }
    ]
  }
}
```

### Auth Actions

Actions are scroll writes that trigger processors:

```dart
// Create account action
shell.put('/identity/actions/create', {
  'pin': '123456',
});

// The KeychainNamespace handles this:
// 1. Generate master key (32 random bytes)
// 2. Generate BIP-39 mnemonic from entropy
// 3. Store master key in keychain indexed by PIN hash
// 4. Create account scroll
// 5. Create session scroll
// 6. Return mnemonic for backup display

// Authenticate action
shell.put('/identity/actions/auth', {
  'pin': '123456',
});

// 1. Look up master key by PIN hash
// 2. If found, create session scroll
// 3. If not found, return error

// Lock action
shell.put('/identity/actions/lock', {});

// 1. Clear session scroll
// 2. Clear derived keys from memory
```

### Mnemonic Backup Screen

```json
{
  "key": "/ui/screens/backup",
  "type": "ui/screen@v1",
  "data": {
    "block": "stack",
    "children": [
      {"block": "text", "content": "Backup Phrase", "style": "heading.medium"},
      {"block": "text", "content": "Write these 12 words in order. They are the ONLY way to recover your account.", "style": "body"},
      {"block": "space", "height": "lg"},
      {
        "block": "repeat",
        "source": "/ui/auth/mnemonic/words",
        "as": "word",
        "render": {
          "block": "stack",
          "direction": "horizontal",
          "children": [
            {"block": "text", "content": "{{word.data.index}}.", "style": "caption"},
            {"block": "text", "content": "{{word.data.word}}"}
          ]
        }
      },
      {"block": "space", "flex": 1},
      {
        "block": "action",
        "label": "I've saved my backup",
        "style": "primary",
        "emit": {"path": "/ui/nav/replace", "data": {"screen": "/ui/screens/home"}}
      }
    ]
  }
}
```

## Acceptance Criteria

- [ ] Guest mode works (no identity)
- [ ] Account creation generates master key
- [ ] BIP-39 mnemonic generated and displayed
- [ ] PIN stores/retrieves master key from keychain
- [ ] Session scroll created on auth
- [ ] Session timeout enforced
- [ ] Lock clears session
- [ ] Unlock with PIN restores session
- [ ] Restore from mnemonic works
- [ ] Multiple accounts supported
- [ ] All screens rendered from blocks
- [ ] Tests cover all auth states

## Files to Create

```
lib/
  src/
    auth/
      auth_processor.dart
      session_manager.dart
      mnemonic.dart
    screens/
      auth/
        welcome.json
        create_pin.json
        backup.json
        restore.json
        lock.json
```

## Related

- #001 Keychain Namespace
- #005 Block Schema
- #006 Block Renderer
