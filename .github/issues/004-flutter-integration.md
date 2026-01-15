# [P1.4] Flutter Integration

**Phase:** 1 - Foundation
**Priority:** Critical
**Labels:** `foundation`, `flutter`, `phase-1`

## Context

Flutter widgets need to consume Scrolls reactively. This issue covers the widgets and patterns that bridge ScrollShell to Flutter's widget tree.

## Specification

### ScrollProvider

InheritedWidget that provides shell access:

```dart
class ScrollProvider extends InheritedWidget {
  final ScrollShell shell;

  const ScrollProvider({
    required this.shell,
    required super.child,
  });

  static ScrollShell of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<ScrollProvider>();
    return provider!.shell;
  }

  static ScrollShell? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ScrollProvider>()?.shell;
  }

  @override
  bool updateShouldNotify(ScrollProvider oldWidget) {
    return shell != oldWidget.shell;
  }
}
```

### ScrollBuilder

Widget that rebuilds on scroll changes:

```dart
class ScrollBuilder extends StatelessWidget {
  final String path;
  final Widget Function(BuildContext, Scroll?) builder;
  final Widget? loading;
  final Widget Function(Object error)? errorBuilder;

  const ScrollBuilder({
    required this.path,
    required this.builder,
    this.loading,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final shell = ScrollProvider.of(context);

    return StreamBuilder<Scroll?>(
      stream: shell.get(path),
      builder: (context, snapshot) {
        if (snapshot.hasError && errorBuilder != null) {
          return errorBuilder!(snapshot.error!);
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading ?? const SizedBox.shrink();
        }
        return builder(context, snapshot.data);
      },
    );
  }
}
```

### ScrollListBuilder

Widget for list of scrolls:

```dart
class ScrollListBuilder extends StatelessWidget {
  final String prefix;
  final Widget Function(BuildContext, List<Scroll>) builder;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final shell = ScrollProvider.of(context);

    return StreamBuilder<List<String>>(
      stream: shell.ls(prefix),
      builder: (context, pathsSnapshot) {
        if (!pathsSnapshot.hasData) {
          return loading ?? const SizedBox.shrink();
        }

        // Get all scrolls for paths
        final streams = pathsSnapshot.data!.map((p) => shell.get(p));
        return StreamBuilder<List<Scroll?>>(
          stream: CombineLatestStream.list(streams),
          builder: (context, scrollsSnapshot) {
            final scrolls = scrollsSnapshot.data
                ?.whereType<Scroll>()
                .toList() ?? [];
            return builder(context, scrolls);
          },
        );
      },
    );
  }
}
```

### Extension Methods

```dart
extension ScrollContextExtension on BuildContext {
  ScrollShell get shell => ScrollProvider.of(this);

  Future<Scroll> put(String path, Map<String, dynamic> data) {
    return shell.put(path, data);
  }

  Stream<Scroll?> get(String path) => shell.get(path);
}
```

### App Bootstrap

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Boot shell from genesis
  final genesis = await Genesis.load();
  final shell = await ScrollShell.boot(genesis);

  runApp(
    ScrollProvider(
      shell: shell,
      child: const ScrollOSApp(),
    ),
  );
}

class ScrollOSApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ScrollBuilder(
        path: '/ui/screen/current',
        builder: (context, scroll) {
          // Render current screen based on scroll
          return ScreenRouter(screen: scroll);
        },
      ),
    );
  }
}
```

## Acceptance Criteria

- [ ] `ScrollProvider` provides shell to widget tree
- [ ] `ScrollBuilder` rebuilds on scroll changes
- [ ] `ScrollListBuilder` handles collections
- [ ] `ScrollProvider.of()` throws if not found
- [ ] `ScrollProvider.maybeOf()` returns null if not found
- [ ] Extension methods for concise access
- [ ] App bootstrap pattern documented
- [ ] Shell lifecycle tied to app lifecycle
- [ ] Tests verify reactive updates

## Technical Notes

### Stream Lifecycle

Streams from `shell.get()` should be properly managed. StreamBuilder handles subscription automatically, but custom usage needs care:

```dart
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  StreamSubscription? _sub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub?.cancel();
    _sub = context.shell.get('/path').listen((scroll) {
      // Handle update
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
```

## Files to Create

```
lib/
  src/
    flutter/
      scroll_provider.dart
      scroll_builder.dart
      scroll_list_builder.dart
      extensions.dart
```

## Related

- #002 Scroll Shell
- #003 Genesis Boot
