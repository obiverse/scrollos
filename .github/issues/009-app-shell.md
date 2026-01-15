# [P4] App Shell

**Phase:** 4 - App Shell
**Priority:** High
**Labels:** `shell`, `navigation`, `phase-4`

## Context

The App Shell is the reusable scaffold — like macOS or Windows SDK. It provides navigation, layout, and common patterns that any ScrollOS app can use.

## Specification

### Navigation as Scrolls

```json
// Current screen
{
  "key": "/ui/nav/current",
  "type": "ui/nav@v1",
  "data": {
    "screen": "/ui/screens/home",
    "params": {},
    "transition": "push"
  }
}

// Navigation stack
{
  "key": "/ui/nav/stack",
  "type": "ui/nav-stack@v1",
  "data": {
    "screens": [
      {"screen": "/ui/screens/home", "params": {}},
      {"screen": "/ui/screens/note", "params": {"id": "note_123"}}
    ]
  }
}
```

### Navigation Actions

```dart
// Push screen
shell.put('/ui/nav/push', {
  'screen': '/ui/screens/note',
  'params': {'id': 'note_123'},
});

// Pop screen
shell.put('/ui/nav/pop', {});

// Replace screen
shell.put('/ui/nav/replace', {
  'screen': '/ui/screens/home',
});

// Reset stack
shell.put('/ui/nav/reset', {
  'screen': '/ui/screens/welcome',
});
```

### Shell Layout Scroll

```json
{
  "key": "/ui/shell/layout",
  "type": "ui/shell@v1",
  "data": {
    "appBar": {
      "block": "stack",
      "direction": "horizontal",
      "padding": {"horizontal": "md", "vertical": "sm"},
      "children": [
        {
          "block": "condition",
          "when": {"path": "/ui/nav/stack", "op": "length.gt", "value": 1},
          "then": {
            "block": "action",
            "icon": "arrow_back",
            "style": "icon",
            "emit": {"path": "/ui/nav/pop"}
          },
          "else": {"block": "space", "width": 48}
        },
        {"block": "text", "content": "{{screen.data.title}}", "style": "heading.small"},
        {"block": "space", "flex": 1},
        {"block": "slot", "name": "appBarActions"}
      ]
    },

    "body": {
      "block": "slot",
      "name": "content"
    },

    "bottomNav": {
      "block": "condition",
      "when": {"path": "/ui/shell/showBottomNav", "equals": true},
      "then": {
        "block": "stack",
        "direction": "horizontal",
        "justify": "spaceAround",
        "padding": {"all": "sm"},
        "children": [
          {"ref": "/ui/shell/nav/home"},
          {"ref": "/ui/shell/nav/vault"},
          {"ref": "/ui/shell/nav/settings"}
        ]
      }
    },

    "drawer": {
      "block": "slot",
      "name": "drawer"
    },

    "overlay": {
      "block": "slot",
      "name": "overlay"
    }
  }
}
```

### Screen Registration

Screens register their shell slots:

```json
{
  "key": "/ui/screens/home",
  "type": "ui/screen@v1",
  "data": {
    "title": "Home",
    "showBottomNav": true,
    "slots": {
      "content": {
        "block": "stack",
        "children": [...]
      },
      "appBarActions": {
        "block": "action",
        "icon": "add",
        "emit": {"path": "/ui/nav/push", "data": {"screen": "/ui/screens/new-note"}}
      }
    }
  }
}
```

### Shell Widget

```dart
class ScrollOSShell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final renderer = BlockRenderer(shell: context.shell);

    return ScrollBuilder(
      path: '/ui/nav/current',
      builder: (context, navScroll) {
        final screenPath = navScroll?.data['screen'] ?? '/ui/screens/boot';

        return ScrollBuilder(
          path: screenPath,
          builder: (context, screenScroll) {
            return Scaffold(
              appBar: _buildAppBar(renderer, screenScroll),
              body: _buildBody(renderer, screenScroll),
              bottomNavigationBar: _buildBottomNav(renderer, screenScroll),
              drawer: _buildDrawer(renderer, screenScroll),
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget? _buildAppBar(BlockRenderer renderer, Scroll? screen) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: renderer.render('/ui/shell/layout', context: {
        'screen': screen?.toJson(),
        'slot': 'appBar',
      }),
    );
  }
}
```

### Modal/Overlay System

```dart
// Show modal
shell.put('/ui/overlay/show', {
  'id': 'confirm-delete',
  'block': {
    'block': 'stack',
    'children': [
      {'block': 'text', 'content': 'Delete note?'},
      {'block': 'action', 'label': 'Cancel', 'emit': {'path': '/ui/overlay/hide'}},
      {'block': 'action', 'label': 'Delete', 'style': 'danger', 'emit': {...}},
    ]
  }
});

// Hide modal
shell.put('/ui/overlay/hide', {});
```

### Deep Linking

```dart
// Register deep link handler
class ScrollOSApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateRoute: (settings) {
        // Parse deep link: scrollos://note/note_123
        final uri = Uri.parse(settings.name ?? '');
        if (uri.scheme == 'scrollos') {
          context.shell.put('/ui/nav/push', {
            'screen': '/ui/screens/${uri.host}',
            'params': {'id': uri.pathSegments.firstOrNull},
          });
        }
        return null;
      },
      home: ScrollOSShell(),
    );
  }
}
```

## Acceptance Criteria

- [ ] `/ui/nav/current` drives screen rendering
- [ ] Navigation stack maintained
- [ ] Push/pop/replace/reset actions work
- [ ] Shell layout defined as scroll
- [ ] Slot system for screen customization
- [ ] App bar renders from shell layout
- [ ] Bottom nav renders conditionally
- [ ] Drawer support
- [ ] Overlay/modal system
- [ ] Deep linking support
- [ ] Transitions/animations
- [ ] Tests cover navigation flows

## Files to Create

```
lib/
  src/
    shell/
      scrollos_shell.dart
      navigation.dart
      overlay.dart
      deep_link.dart
    screens/
      shell/
        layout.json
        nav_item.json
```

## Related

- #005 Block Schema
- #006 Block Renderer
- #007 Theme System
- #008 Auth Flow
