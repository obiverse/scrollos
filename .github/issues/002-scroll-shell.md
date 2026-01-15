# [P1.2] Scroll Shell

**Phase:** 1 - Foundation
**Priority:** Critical
**Labels:** `foundation`, `core`, `phase-1`

## Context

The Scroll Shell is the Single Source of Truth (SSOT) for all app state. It wraps the 9S Kernel and provides the reactive interface that Flutter widgets consume.

Coming from ngrx: Shell = Store, Scrolls = State, 5 ops = Actions, `sub()` = Effects.

## Specification

### Core Interface

```dart
abstract interface class ScrollShell {
  /// Reactive read - emits current value and updates
  Stream<Scroll?> get(String path);

  /// Write data, returns written scroll
  Future<Scroll> put(String path, Map<String, dynamic> data);

  /// Write scroll with preserved type/metadata
  Future<Scroll> putScroll(Scroll scroll);

  /// Reactive list - emits paths and updates
  Stream<List<String>> ls(String prefix);

  /// Watch pattern for changes
  Stream<Scroll> sub(String pattern);

  /// Soft delete (marks deleted, keeps history)
  Future<void> del(String path);

  /// Release resources
  Future<void> close();

  /// Boot from genesis scroll
  static Future<ScrollShell> boot(Scroll genesis);
}
```

### Reactivity Model

```dart
// get() returns a Stream that:
// 1. Immediately emits current value (or null)
// 2. Emits on every write to that path
// 3. Completes when shell closes

final stream = shell.get("/ui/theme/current");
stream.listen((scroll) {
  // Fires immediately with current theme
  // Fires again whenever theme changes
});
```

### Mount Configuration

Genesis scroll defines mounts:

```json
{
  "mounts": [
    {"path": "/ui", "backend": "memory"},
    {"path": "/vault", "backend": "store", "encrypted": true}
  ]
}
```

Shell parses and creates namespaces accordingly.

## Acceptance Criteria

- [ ] `ScrollShell` class implemented
- [ ] `get()` returns reactive `Stream<Scroll?>`
- [ ] `put()` writes and notifies watchers
- [ ] `ls()` returns reactive `Stream<List<String>>`
- [ ] `sub()` watches patterns with glob support
- [ ] `del()` soft-deletes with `deleted: true` metadata
- [ ] `close()` releases all resources
- [ ] `boot()` parses genesis and mounts namespaces
- [ ] Memory, File, Store backends supported
- [ ] Keychain backend integrated (from #001)
- [ ] Tests cover reactive behavior

## Technical Notes

### Stream Implementation

```dart
Stream<Scroll?> get(String path) async* {
  // Emit current value
  final current = _kernel.read(path);
  if (current.isOk) yield current.value;

  // Watch for changes
  final watchResult = _kernel.watch(path);
  if (watchResult.isOk) {
    yield* watchResult.value;
  }
}
```

### Backend Factory

```dart
Namespace _createBackend(Map<String, dynamic> config) {
  return switch (config['backend']) {
    'memory' => MemoryNamespace(),
    'file' => FileNamespace(config['location'] ?? 'data'),
    'store' => Store.open(config['location'] ?? 'store', _getKey()),
    'keychain' => KeychainNamespace(),
    _ => throw ArgumentError('Unknown backend: ${config['backend']}'),
  };
}
```

## Files to Create

```
lib/
  src/
    shell/
      scroll_shell.dart
      shell_impl.dart
      backend_factory.dart
```

## Related

- #001 Keychain Namespace
- #003 Genesis Boot
- [nine_s_dart Kernel](../nine_s_dart/lib/src/kernel/kernel.dart)
