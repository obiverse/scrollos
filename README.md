# ScrollOS

> Civil Computing Foundation — Everything is a Scroll

[![Phase](https://img.shields.io/badge/Phase-1%20Foundation-blue)]()
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android-green)]()
[![License](https://img.shields.io/badge/License-MIT-yellow)]()

## Vision

ScrollOS is a universal app foundation where:

- **Everything is a Scroll** — the single data primitive
- **Five operations rule all** — read, write, list, watch, close (frozen forever)
- **Security is structural** — not bolted on, baked into paths
- **UI renders from state** — blocks compose from Scrolls
- **You own your keys** — civil, sovereign, non-custodial

Think of it as **macOS/Windows SDK for Flutter apps**, built on the [9S Protocol](https://github.com/obiverse/nine_s_dart).

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER INTERFACE                            │
│              (Block Renderer: Scrolls → Widgets)                 │
├─────────────────────────────────────────────────────────────────┤
│                         SCROLL SHELL                             │
│       get    put    ls    sub    close (5 frozen ops)           │
├─────────────────────────────────────────────────────────────────┤
│                         KERNEL (Router)                          │
│   /ui/*     → Memory     /vault/*  → Encrypted Store            │
│   /settings/* → File     /identity/* → Keychain                 │
├─────────────────────────────────────────────────────────────────┤
│                     CRYPTOGRAPHIC FOUNDATION                     │
│       PIN → Keychain → Master Key → HKDF → App Keys             │
├─────────────────────────────────────────────────────────────────┤
│                           9S CORE                                │
│        (five frozen ops, Result types, immutable Scrolls)        │
└─────────────────────────────────────────────────────────────────┘
```

## The Block Alphabet

10 primitives compose any UI:

| Block | Purpose |
|-------|---------|
| `stack` | Arrange children vertically/horizontally |
| `text` | Display text with styles |
| `input` | Capture user input |
| `action` | Buttons, taps, gestures |
| `image` | Display media |
| `space` | Margins, dividers |
| `scroll` | Scrollable regions |
| `condition` | Show/hide by state |
| `repeat` | Render lists |
| `slot` | Composition points |

## Quick Start

```dart
import 'package:scrollos/scrollos.dart';

void main() async {
  // Boot from genesis
  final shell = await ScrollShell.boot(Genesis.default_);

  runApp(
    ScrollProvider(
      shell: shell,
      child: ScrollOSApp(),
    ),
  );
}

// Render UI from scrolls
class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScrollBuilder(
      path: '/ui/screens/home',
      builder: (context, scroll) {
        return BlockRenderer.render(scroll);
      },
    );
  }
}
```

## Roadmap

- [x] **Phase 0**: Flutter project setup
- [ ] **Phase 1**: Foundation (Keychain, Shell, Genesis, Flutter integration)
- [ ] **Phase 2**: Block System (Schema, Renderer, Theme)
- [ ] **Phase 3**: Auth Flow (Guest, Account, Session)
- [ ] **Phase 4**: App Shell (Navigation, Layout, Vault app)

See [ROADMAP.md](./ROADMAP.md) for details.

## Documentation

- [VISION.md](./VISION.md) — Architecture and philosophy
- [ROADMAP.md](./ROADMAP.md) — Implementation phases
- [Issues](./.github/issues/) — Detailed specifications

## Dependencies

- [nine_s_dart](https://github.com/obiverse/nine_s_dart) — The 9S Protocol
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) — Keychain integration
- [pointycastle](https://pub.dev/packages/pointycastle) — Crypto primitives

## Philosophy

### Plan 9 → ScrollOS
- Plan 9: "Everything is a file"
- ScrollOS: "Everything is a Scroll"

### SICP
- Use ≠ Representation
- The shell's 5 ops are the interface

### Categorical Imperative
- "Code as if your pattern were universal law"
- The 5 ops are frozen forever

## Contributing

This project follows the 9S development ethos:

1. Wake context before working
2. Search before writing
3. Delete before adding
4. Challenge assumptions
5. No apologies — fix and move on

## License

MIT © Obiverse
