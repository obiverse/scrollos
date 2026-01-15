# ScrollOS Vision

> "Everything is a Scroll. Five operations. Frozen. Never a sixth."

## The Problem

Traditional apps each reinvent:
- State management
- Persistence
- Security
- Sync
- UI rendering

This leads to fragmented, insecure, non-composable software.

## The Solution: Civil Computing

**ScrollOS** is a universal app foundation where:

1. **Everything is a Scroll** — the single data primitive
2. **Five operations rule all** — read, write, list, watch, close (frozen forever)
3. **Security is structural** — not bolted on, baked into paths
4. **UI renders from state** — blocks compose from Scrolls
5. **You own your keys** — civil, sovereign, non-custodial

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER INTERFACE                            │
│              (Block Renderer: Scrolls → Widgets)                 │
├─────────────────────────────────────────────────────────────────┤
│                         SCROLL SHELL                             │
│   ┌─────────────────────────────────────────────────────────┐   │
│   │    get    put    ls    sub    close                     │   │
│   │                                                          │   │
│   │    The ONLY interface. No other data access exists.      │   │
│   └─────────────────────────────────────────────────────────┘   │
├─────────────────────────────────────────────────────────────────┤
│                         KERNEL (Router)                          │
│   /ui/*        → Memory    (ephemeral UI state)                 │
│   /cache/*     → Memory    (with history)                       │
│   /settings/*  → File      (preferences)                        │
│   /vault/*     → Store     (encrypted, auditable)               │
│   /identity/*  → Keychain  (sovereign keys)                     │
│   /network/*   → Remote    (sync, federation)                   │
├─────────────────────────────────────────────────────────────────┤
│                     CRYPTOGRAPHIC FOUNDATION                     │
│   ┌─────────────────────────────────────────────────────────┐   │
│   │  PIN → Keychain Index → Master Key → HKDF → App Keys    │   │
│   │  Platform Keychain (iOS/Android) protects master key     │   │
│   │  You can change PIN without changing keys                │   │
│   │  Multiple accounts = multiple master keys                │   │
│   └─────────────────────────────────────────────────────────┘   │
├─────────────────────────────────────────────────────────────────┤
│                           9S CORE                                │
│        (five frozen ops, Result types, immutable Scrolls)        │
└─────────────────────────────────────────────────────────────────┘
```

---

## The Block Alphabet

10 primitives compose any UI:

| Block | Purpose | Example |
|-------|---------|---------|
| `stack` | Arrange children | Layouts, forms |
| `text` | Display text | Labels, headings |
| `input` | Capture text | Forms, search |
| `action` | Trigger operation | Buttons, links |
| `image` | Display media | Avatars, icons |
| `space` | Empty rhythm | Margins, dividers |
| `scroll` | Scrollable region | Lists, feeds |
| `condition` | Show/hide by state | Auth gates |
| `repeat` | Render list | Dynamic lists |
| `slot` | Named insertion | Composition |

**10 blocks. Any UI. All driven by Scrolls.**

---

## Genesis Scroll

Every app boots from a genesis scroll — the BIOS of ScrollOS:

```json
{
  "key": "/system/genesis",
  "type": "system/genesis@v1",
  "data": {
    "version": "1.0.0",
    "mounts": [
      {"path": "/ui", "backend": "memory"},
      {"path": "/cache", "backend": "memory", "history": true},
      {"path": "/settings", "backend": "file"},
      {"path": "/vault", "backend": "store", "encrypted": true},
      {"path": "/identity", "backend": "keychain"}
    ],
    "entry": "/ui/screen/boot"
  }
}
```

---

## Civil Security Model

```
PIN (user remembers)
  │
  └──► Keychain Index ──► Master Key (platform protects)
                              │
                              ├──► HKDF("vault") ──► Vault encryption key
                              ├──► HKDF("sync") ──► Sync encryption key
                              └──► HKDF("identity") ──► Nostr/Bitcoin keys
```

**Civil means:**
- You hold the keys (sovereign)
- Platform protects them (secure)
- No custody (non-custodial)
- No permission needed (permissionless)

---

## Philosophical Foundation

### Plan 9 → ScrollOS
- Plan 9: "Everything is a file"
- ScrollOS: "Everything is a Scroll"
- Files had: name, owner, mode, size
- Scrolls have: key, type, metadata, data (semantic richness)

### SICP Principle
- Use ≠ Representation
- The shell's 5 ops are the interface
- Memory, file, encrypted, network — same API

### Categorical Imperative
- "Code as if your pattern were universal law"
- The 5 ops are frozen forever
- Extension via new namespaces, never new verbs

---

## Why This Matters

Most apps are:
- **Fragmented** — each reinvents state, security, sync
- **Insecure** — security bolted on as afterthought
- **Siloed** — data trapped in app-specific formats
- **Opaque** — no audit trail, no history

ScrollOS apps are:
- **Unified** — one data primitive (Scroll), one interface (Shell)
- **Secure by design** — paths enforce boundaries
- **Composable** — mount namespaces like filesystems
- **Auditable** — every change is a patch with history

---

## Target

Build a reusable app foundation — like macOS or Windows SDK — where:

1. Any Flutter app can be built on ScrollOS
2. Security is guaranteed by the architecture
3. UI is declarative blocks rendered from Scrolls
4. State is SSOT in the Shell
5. Apps become intelligent agents speaking Scrolls

---

*ScrollOS: Civil Computing for Sovereign Individuals*
