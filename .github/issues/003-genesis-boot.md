# [P1.3] Genesis Boot

**Phase:** 1 - Foundation
**Priority:** Critical
**Labels:** `foundation`, `core`, `phase-1`

## Context

The Genesis Scroll is the BIOS of ScrollOS. It defines how the system boots: what namespaces to mount, what theme to use, where to start.

Everything is a Scroll — even the system configuration.

## Specification

### Genesis Scroll Schema

```dart
// Type: system/genesis@v1
{
  "key": "/system/genesis",
  "type": "system/genesis@v1",
  "data": {
    "version": "1.0.0",
    "app": {
      "id": "com.obiverse.scrollos",
      "name": "ScrollOS"
    },
    "mounts": [
      {
        "path": "/ui",
        "backend": "memory",
        "description": "Ephemeral UI state"
      },
      {
        "path": "/cache",
        "backend": "memory",
        "history": true,
        "description": "Cache with undo"
      },
      {
        "path": "/settings",
        "backend": "file",
        "location": "settings",
        "description": "User preferences"
      },
      {
        "path": "/vault",
        "backend": "store",
        "encrypted": true,
        "location": "vault",
        "description": "Encrypted data"
      },
      {
        "path": "/identity",
        "backend": "keychain",
        "description": "Sovereign keys"
      }
    ],
    "theme": "/ui/theme/default",
    "entry": "/ui/screen/boot",
    "timeout": {
      "session": 300000,
      "lock": 60000
    }
  }
}
```

### Boot Sequence

```
1. Load genesis scroll (embedded or from file)
2. Parse mount configuration
3. Create namespaces for each mount
4. Mount namespaces to kernel
5. Write genesis to /system/genesis
6. Load theme from genesis.theme
7. Navigate to genesis.entry
8. Shell ready
```

### Default Genesis

The app ships with a default genesis that can be overridden:

```dart
class Genesis {
  static Scroll get defaultGenesis => Scroll(
    key: '/system/genesis',
    type_: 'system/genesis@v1',
    data: {
      'version': '1.0.0',
      'mounts': [...],
      'entry': '/ui/screen/boot',
    },
  );

  static Future<Scroll> load() async {
    // Try to load from settings, fallback to default
    final stored = await _loadStored();
    return stored ?? defaultGenesis;
  }
}
```

## Acceptance Criteria

- [ ] `Genesis` class with default scroll
- [ ] Genesis schema validation
- [ ] `Genesis.load()` loads stored or default
- [ ] `ScrollShell.boot(genesis)` executes boot sequence
- [ ] Mounts created in correct order (keychain first for keys)
- [ ] Theme loaded and applied
- [ ] Entry screen resolved
- [ ] Genesis persisted to `/system/genesis`
- [ ] Version migration support (future)
- [ ] Tests cover boot sequence

## Technical Notes

### Mount Order Matters

Keychain must mount first (provides encryption keys):

```dart
final sortedMounts = genesis.data['mounts'].toList()
  ..sort((a, b) {
    // Keychain first
    if (a['backend'] == 'keychain') return -1;
    if (b['backend'] == 'keychain') return 1;
    return 0;
  });
```

### Encrypted Mount Key Resolution

```dart
if (config['encrypted'] == true) {
  // Get key from keychain namespace
  final keyScroll = await shell.get('/identity/keys/vault').first;
  final key = keyScroll?.data['key'] as List<int>?;
  return Store.open(location, key);
}
```

## Files to Create

```
lib/
  src/
    genesis/
      genesis.dart
      genesis_schema.dart
      boot_sequence.dart
```

## Related

- #001 Keychain Namespace (provides keys)
- #002 Scroll Shell (boots from genesis)
- [VISION.md - Genesis Scroll](../VISION.md)
