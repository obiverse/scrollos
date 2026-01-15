# ScrollOS Roadmap

## Phase 1: Foundation
**Goal:** Boot a Flutter app from a genesis scroll

### 1.1 Keychain Namespace
- [ ] `KeychainNamespace` implementing 9S `Namespace` interface
- [ ] PIN → Keychain index mapping
- [ ] Master key generation (32 bytes random)
- [ ] Master key storage in platform keychain
- [ ] HKDF key derivation for app-specific keys
- [ ] PIN change without key change
- [ ] Multiple account support

### 1.2 Scroll Shell
- [ ] `ScrollShell` class wrapping `Kernel`
- [ ] Genesis scroll parsing and boot sequence
- [ ] Mount table configuration from genesis
- [ ] Reactive `get()` returning `Stream<Scroll?>`
- [ ] `put()`, `ls()`, `sub()`, `close()` implementations
- [ ] `del()` convenience (soft delete)

### 1.3 Genesis Boot
- [ ] Default genesis scroll definition
- [ ] `ScrollShell.boot(genesis)` factory
- [ ] Mount namespaces from genesis config
- [ ] Entry screen resolution from genesis

### 1.4 Flutter Integration
- [ ] `ScrollProvider` InheritedWidget
- [ ] `ScrollBuilder` widget (reactive rendering)
- [ ] `useScroll(path)` hook pattern
- [ ] Shell lifecycle tied to app lifecycle

---

## Phase 2: Block System
**Goal:** Render any UI from scroll definitions

### 2.1 Block Schema
- [ ] `ui/block@v1` scroll type definition
- [ ] Block type enum: stack, text, input, action, image, space, scroll, condition, repeat, slot
- [ ] Block data validation
- [ ] Nested block resolution (children, refs)

### 2.2 Block Renderer
- [ ] `BlockRenderer` class
- [ ] Block type → Widget builder registry
- [ ] Recursive rendering for nested blocks
- [ ] Ref resolution (`{"ref": "/ui/blocks/foo"}`)
- [ ] Template interpolation (`{{scroll.data.title}}`)

### 2.3 Core Blocks
- [ ] `StackBlock` — Row/Column with alignment
- [ ] `TextBlock` — Text with style refs
- [ ] `InputBlock` — TextField with bindings
- [ ] `ActionBlock` — Button/GestureDetector with events
- [ ] `ImageBlock` — Image/Icon rendering
- [ ] `SpaceBlock` — SizedBox/Divider
- [ ] `ScrollBlock` — ListView/SingleChildScrollView
- [ ] `ConditionBlock` — Visibility based on scroll state
- [ ] `RepeatBlock` — ListView.builder from scroll list
- [ ] `SlotBlock` — Named slot for composition

### 2.4 Theme System
- [ ] `/ui/theme/current` scroll structure
- [ ] Color palette as scroll data
- [ ] Typography scale as scroll data
- [ ] Spacing scale as scroll data
- [ ] Theme inheritance and overrides

---

## Phase 3: Auth Flow
**Goal:** Guest and authenticated sessions

### 3.1 Guest Mode
- [ ] Boot without identity
- [ ] Ephemeral storage only (memory namespaces)
- [ ] "Create Account" / "Restore Account" paths

### 3.2 Account Creation
- [ ] PIN entry screen (block-based)
- [ ] Master key generation
- [ ] Keychain storage
- [ ] BIP-39 mnemonic display (backup)
- [ ] Session scroll creation at `/identity/session`

### 3.3 Account Restore
- [ ] BIP-39 mnemonic entry (block-based)
- [ ] Master key derivation from mnemonic
- [ ] PIN assignment
- [ ] Keychain storage
- [ ] Session restoration

### 3.4 Session Management
- [ ] `/identity/session` scroll structure
- [ ] Auto-lock after timeout
- [ ] PIN re-entry for unlock
- [ ] Session expiry handling
- [ ] Multi-account switching

---

## Phase 4: App Shell
**Goal:** Reusable app scaffold

### 4.1 Navigation
- [ ] `/ui/nav/current` scroll for active route
- [ ] `/ui/nav/stack` for navigation history
- [ ] Push/pop via scroll writes
- [ ] Deep linking support

### 4.2 Layout Shell
- [ ] App bar as block composition
- [ ] Content area with screen switching
- [ ] Bottom navigation as blocks
- [ ] Drawer/sidebar as blocks
- [ ] Overlay/modal system

### 4.3 Settings Screens
- [ ] Settings list as repeat block
- [ ] Toggle settings bound to `/settings/*`
- [ ] Theme picker
- [ ] Account management

### 4.4 First App Surface: Vault
- [ ] Note list from `/vault/notes/*`
- [ ] Note detail screen
- [ ] Note creation
- [ ] Note editing
- [ ] Search/filter

---

## Phase 5: Advanced Features
**Goal:** Production-ready capabilities

### 5.1 Sync
- [ ] Network namespace for remote storage
- [ ] Conflict resolution strategy
- [ ] Offline-first with sync queue
- [ ] Sync status indicators

### 5.2 Nostr Identity
- [ ] Nostr key derivation from master key
- [ ] NIP-01 event signing
- [ ] Profile as scroll
- [ ] Relay configuration

### 5.3 Bitcoin Integration
- [ ] Bitcoin key derivation (BIP-84)
- [ ] Address generation
- [ ] Balance display
- [ ] Transaction signing (future)

### 5.4 Plugin System
- [ ] Custom block types
- [ ] Custom namespace backends
- [ ] Processor registration
- [ ] Sandboxed execution

---

## Milestones

| Milestone | Deliverable | Criteria |
|-----------|-------------|----------|
| M1 | Foundation | App boots from genesis, PIN creates account |
| M2 | Blocks | UI renders entirely from scrolls |
| M3 | Auth | Guest → Account → Session flow complete |
| M4 | Shell | Reusable app scaffold with nav/layout |
| M5 | Vault | First real app: encrypted notes |
| M6 | Sync | Multi-device capability |
| M7 | Identity | Nostr/Bitcoin integration |

---

## Principles

1. **Everything is a Scroll** — no exceptions
2. **Five ops forever** — extend via namespaces
3. **Security is structural** — paths enforce boundaries
4. **UI is declarative** — blocks from scrolls
5. **Civil computing** — sovereign, non-custodial
