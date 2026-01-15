# ScrollOS Vault: Secure Computing Environment

## Vision

ScrollOS Vault is a **secure, Bitcoin-native desktop environment** where all computation happens through Scrolls. It combines:

- **Rust interpreter** - The security boundary that validates and executes all Scrolls
- **Bitcoin cryptography** - Identity, signing, and economic security
- **Nostr protocol** - Decentralized messaging and authentication
- **Electron shell** - Cross-platform desktop with IPC
- **React UI** - Thin, declarative presentation layer

Every process speaks Scroll. Every action is cryptographically signed. Every state change is auditable.

---

## Architecture Layers

```
┌─────────────────────────────────────────┐
│           React UI (Renderer)           │  ← Presentation only
├─────────────────────────────────────────┤
│         Electron IPC Bridge             │  ← Message passing
├─────────────────────────────────────────┤
│      Rust ScrollOS Interpreter          │  ← Security boundary
│  ┌─────────────────────────────────┐    │
│  │  Scroll VFS    │  Processors    │    │
│  ├─────────────────────────────────┤    │
│  │  Bitcoin Signer │ Nostr Client  │    │
│  └─────────────────────────────────┘    │
├─────────────────────────────────────────┤
│     Encrypted Storage (SQLite/Sled)     │  ← Persistence
└─────────────────────────────────────────┘
```

---

## Component Responsibilities

### React UI (Renderer Process)

**Does:**
- Render Scroll data as UI components
- Capture user input as Scroll requests
- Subscribe to Scroll state changes
- Display QR codes for auth flows

**Does NOT:**
- Store sensitive data
- Execute business logic
- Sign transactions
- Access network directly

```typescript
// UI sends Scroll request via IPC
ipcRenderer.send('scroll:put', {
  key: 'action:send-bitcoin',
  type: 'vault/action-request',
  metadata: { verb: 'send', requiresAuth: true },
  data: { to: 'bc1q...', amount: 50000 }
});

// UI subscribes to state
ipcRenderer.on('scroll:event', (event, scroll) => {
  updateState(scroll);
});
```

### Electron Main Process (IPC Bridge)

**Does:**
- Route Scrolls between UI and Rust
- Manage window lifecycle
- Handle system events

**Does NOT:**
- Interpret Scroll contents
- Make security decisions
- Store keys

```typescript
// Bridge to Rust via native module or child process
ipcMain.on('scroll:put', async (event, scroll) => {
  const result = await rustInterpreter.process(scroll);
  event.reply('scroll:result', result);
});
```

### Rust Interpreter (Security Boundary)

**Does:**
- Validate all incoming Scrolls
- Execute processors in sandbox
- Sign Bitcoin transactions
- Manage Nostr keys
- Enforce capability-based access
- Encrypt/decrypt sensitive data

**This is the trust boundary.** Nothing outside Rust touches keys or makes security decisions.

```rust
pub struct ScrollInterpreter {
    vfs: ScrollVFS,
    processors: ProcessorRegistry,
    bitcoin_signer: BitcoinSigner,
    nostr_client: NostrClient,
}

impl ScrollInterpreter {
    pub fn process(&mut self, scroll: Scroll) -> Result<Scroll, ScrollError> {
        // 1. Validate scroll structure
        self.validate(&scroll)?;

        // 2. Check capabilities
        self.authorize(&scroll)?;

        // 3. Route to processor
        let processor = self.processors.find(&scroll.scroll_type)?;

        // 4. Execute in sandbox
        let result = processor.execute(scroll)?;

        // 5. Store result
        self.vfs.put(result.clone())?;

        Ok(result)
    }
}
```

### Encrypted Storage

All Scrolls at rest are encrypted with keys derived from user's master seed.

```rust
pub struct EncryptedVFS {
    db: sled::Db,
    cipher: ChaCha20Poly1305,
}

impl EncryptedVFS {
    pub fn put(&self, scroll: Scroll) -> Result<()> {
        let plaintext = serialize(&scroll)?;
        let ciphertext = self.cipher.encrypt(&plaintext)?;
        self.db.insert(scroll.key.as_bytes(), ciphertext)?;
        Ok(())
    }
}
```

---

## Domain Models

### 1. Wallet Domain

#### Scrolls

```typescript
// Master wallet (encrypted)
{
  key: "wallet:master",
  type: "vault/wallet",
  metadata: {
    kingdom: "financial",
    class: "wallet",
    encrypted: true
  },
  data: {
    // Encrypted: xpub, derivation paths
  }
}

// Derived address
{
  key: "wallet:address/0",
  type: "vault/address",
  metadata: {
    kingdom: "financial",
    class: "address",
    index: 0,
    used: false
  },
  data: {
    address: "bc1q...",
    path: "m/84'/0'/0'/0/0"
  }
}

// Transaction
{
  key: "wallet:tx/abc123",
  type: "vault/transaction",
  metadata: {
    kingdom: "financial",
    class: "transaction",
    status: "pending", // pending | broadcast | confirmed
    verb: "send",
    subject: "wallet:master",
    object: "amount:50000"
  },
  data: {
    txid: "abc123...",
    hex: "0200000001...",
    inputs: [...],
    outputs: [...],
    fee: 1500
  }
}

// UTXO
{
  key: "wallet:utxo/txid:vout",
  type: "vault/utxo",
  metadata: {
    kingdom: "financial",
    class: "utxo",
    spent: false
  },
  data: {
    txid: "...",
    vout: 0,
    value: 100000,
    script: "..."
  }
}
```

#### Processors

- `proc:wallet/balance-calculator` - Sum unspent UTXOs
- `proc:wallet/tx-builder` - Create unsigned transaction
- `proc:wallet/tx-signer` - Sign with private key (high security)
- `proc:wallet/tx-broadcaster` - Submit to network
- `proc:wallet/address-generator` - Derive next address

### 2. Chat Domain (Nostr-based)

#### Scrolls

```typescript
// Contact
{
  key: "chat:contact/npub1...",
  type: "vault/contact",
  metadata: {
    kingdom: "social",
    class: "contact",
    subject: "npub1..."
  },
  data: {
    pubkey: "npub1...",
    name: "Alice",
    nip05: "alice@example.com"
  }
}

// Conversation
{
  key: "chat:conv/npub1...",
  type: "vault/conversation",
  metadata: {
    kingdom: "social",
    class: "conversation",
    participants: ["self", "npub1..."]
  },
  data: {
    lastMessageAt: "2024-01-15T10:30:00Z"
  }
}

// Message (NIP-04 encrypted)
{
  key: "chat:msg/conv-id/timestamp",
  type: "vault/message",
  metadata: {
    kingdom: "social",
    class: "message",
    subject: "npub1...", // sender
    verb: "says",
    tense: "past",
    encrypted: true
  },
  data: {
    content: "...", // encrypted
    nostrEventId: "..."
  }
}

// Typing indicator (ephemeral)
{
  key: "chat:typing/conv-id/npub1...",
  type: "vault/ephemeral",
  metadata: {
    kingdom: "social",
    class: "presence",
    ephemeral: true,
    ttl: 5000
  },
  data: {}
}
```

#### Processors

- `proc:chat/encrypt-message` - NIP-04 encryption
- `proc:chat/decrypt-message` - NIP-04 decryption
- `proc:chat/publish-event` - Send to relays
- `proc:chat/fetch-events` - Query relays

### 3. Authenticator Domain

#### Scrolls

```typescript
// Auth session
{
  key: "auth:session/sess-123",
  type: "vault/auth-session",
  metadata: {
    kingdom: "security",
    class: "session",
    status: "pending", // pending | approved | denied | expired
    verb: "requests",
    subject: "app:external-app",
    object: "permission:sign-message"
  },
  data: {
    challenge: "Sign this message: ...",
    origin: "https://example.com",
    requestedAt: "2024-01-15T10:30:00Z",
    expiresAt: "2024-01-15T10:35:00Z"
  }
}

// QR code payload
{
  key: "auth:qr/qr-456",
  type: "vault/qr-payload",
  metadata: {
    kingdom: "security",
    class: "qr",
    purpose: "login" // login | sign | connect
  },
  data: {
    payload: "nostr+walletconnect://...",
    sessionKey: "sess-123"
  }
}

// Approval record
{
  key: "auth:approval/appr-789",
  type: "vault/approval",
  metadata: {
    kingdom: "security",
    class: "approval",
    verb: "approved",
    subject: "user:self",
    object: "session:sess-123"
  },
  data: {
    signature: "...",
    approvedAt: "2024-01-15T10:31:00Z"
  }
}
```

#### Processors

- `proc:auth/generate-qr` - Create QR with session
- `proc:auth/verify-request` - Validate incoming auth request
- `proc:auth/sign-challenge` - Sign with Nostr key
- `proc:auth/broadcast-approval` - Send approval via relay

### 4. Settings Domain

```typescript
// User preferences
{
  key: "settings:preferences",
  type: "vault/settings",
  metadata: {
    kingdom: "system",
    class: "config"
  },
  data: {
    theme: "dark",
    currency: "USD",
    language: "en"
  }
}

// Relay configuration
{
  key: "settings:relays",
  type: "vault/relay-config",
  metadata: {
    kingdom: "system",
    class: "config"
  },
  data: {
    relays: [
      { url: "wss://relay.damus.io", read: true, write: true },
      { url: "wss://nos.lol", read: true, write: false }
    ]
  }
}

// Security policy
{
  key: "settings:security",
  type: "vault/security-policy",
  metadata: {
    kingdom: "system",
    class: "policy"
  },
  data: {
    requireAuthForSend: true,
    maxAutoApproveAmount: 10000, // sats
    sessionTimeout: 300000 // ms
  }
}
```

---

## Security Model

### Capability-Based Access

Every action requires explicit capability:

```rust
enum Capability {
    ReadPublic,           // Read non-sensitive Scrolls
    ReadEncrypted,        // Decrypt and read sensitive Scrolls
    WriteSettings,        // Modify settings
    SignMessage,          // Sign arbitrary message
    SignTransaction,      // Sign Bitcoin transaction
    BroadcastTransaction, // Send to network
    ManageKeys,           // Import/export keys
}
```

UI requests carry no implicit authority. Rust checks every action.

### Authentication Flow (QR Code)

```
External App                    Vault UI                    Rust Interpreter
     │                              │                              │
     │ ───── Display QR ──────────► │                              │
     │                              │                              │
     │       User scans with        │                              │
     │       mobile/camera          │                              │
     │                              │                              │
     │ ◄──── QR contains ────────── │                              │
     │       session request        │                              │
     │                              │                              │
     │ ───── Send challenge ──────► │ ───── Create session ──────► │
     │       via relay              │       Scroll                 │
     │                              │                              │
     │                              │ ◄──── Display approval ───── │
     │                              │       dialog                 │
     │                              │                              │
     │                              │ ───── User approves ───────► │
     │                              │                              │
     │                              │ ◄──── Signed response ────── │
     │                              │                              │
     │ ◄──── Receive approval ───── │                              │
     │       via relay              │                              │
```

### Transaction Signing Flow

```
UI                          Rust Interpreter
│                                  │
│ ── Send request Scroll ────────► │
│    (to, amount)                  │
│                                  │
│ ◄── Auth challenge Scroll ────── │
│    (require approval)            │
│                                  │
│ ── User approves ──────────────► │
│                                  │
│                           [Build tx from UTXOs]
│                           [Sign with private key]
│                           [Broadcast to network]
│                                  │
│ ◄── Transaction Scroll ───────── │
│    (txid, status)                │
```

---

## IPC Protocol

All communication between Electron and Rust uses Scrolls:

```typescript
// Request
{
  key: "ipc:req/req-123",
  type: "ipc/request",
  metadata: {
    action: "put" | "get" | "query" | "subscribe"
  },
  data: {
    // Scroll or query parameters
  }
}

// Response
{
  key: "ipc:res/req-123",
  type: "ipc/response",
  metadata: {
    status: "success" | "error",
    requestKey: "ipc:req/req-123"
  },
  data: {
    // Result Scroll or error
  }
}

// Event (subscription)
{
  key: "ipc:event/evt-456",
  type: "ipc/event",
  metadata: {
    subscription: "wallet:tx/*"
  },
  data: {
    // Changed Scroll
  }
}
```

---

## Implementation Phases

### Phase 1: Rust Core
- [ ] Scroll struct and serialization
- [ ] In-memory VFS
- [ ] Basic processor registry
- [ ] IPC bridge (neon-bindings or tauri)

### Phase 2: Bitcoin Integration
- [ ] BIP-39 seed generation/recovery
- [ ] BIP-84 address derivation
- [ ] PSBT creation and signing
- [ ] Electrum/Esplora client for broadcast

### Phase 3: Nostr Integration
- [ ] NIP-01 event creation
- [ ] NIP-04 encryption
- [ ] Relay connection management
- [ ] NIP-46 (Nostr Connect) for auth

### Phase 4: Electron Shell
- [ ] IPC setup with Rust
- [ ] Window management
- [ ] System tray
- [ ] Deep linking for QR flows

### Phase 5: React UI
- [ ] Scroll state management
- [ ] Wallet views (balance, send, receive)
- [ ] Chat views (conversations, messages)
- [ ] Auth approval dialogs
- [ ] Settings

### Phase 6: Security Hardening
- [ ] Encrypted storage
- [ ] Memory zeroization
- [ ] Capability enforcement
- [ ] Audit logging

---

## Tech Stack

| Component | Technology | Rationale |
|-----------|------------|-----------|
| Core interpreter | Rust | Memory safety, no GC, crypto libraries |
| Storage | sled or SQLite | Embedded, encrypted |
| Bitcoin | rust-bitcoin, BDK | Battle-tested |
| Nostr | nostr-sdk | Active development |
| Desktop shell | Electron or Tauri | Cross-platform, Rust integration |
| UI | React + TypeScript | Fast iteration |
| IPC | neon-bindings or Tauri IPC | Type-safe bridge |

---

## Open Questions

1. **Tauri vs Electron?** Tauri is Rust-native but younger ecosystem. Electron has more tooling but larger bundle.

2. **Key storage?** OS keychain vs encrypted file vs hardware wallet?

3. **Multi-device sync?** Use Nostr relays to sync Scrolls between devices?

4. **Recovery flow?** BIP-39 seed phrase covers Bitcoin, but what about Nostr keys and app state?

5. **Plugin system?** Can third-party processors be loaded safely?

---

## Why This Matters

Most Bitcoin wallets are either:
- **Custodial**: Convenient but you don't own keys
- **Non-custodial but complex**: Own keys but bad UX
- **Siloed**: Wallet, chat, auth are separate apps

ScrollOS Vault unifies these with a single security model. You hold one seed that derives all keys. Every action is a Scroll that can be audited, synced, and extended.

The Rust interpreter is your trusted computing base. Everything else is untrusted UI.

This is what "don't trust, verify" looks like as an application architecture.
