# [P2.4] Theme System

**Phase:** 2 - Block System
**Priority:** High
**Labels:** `blocks`, `theme`, `phase-2`

## Context

Themes in ScrollOS are Scrolls. Colors, typography, spacing — all defined as Scrolls that the Block Renderer consumes. This enables runtime theme switching and user customization.

## Specification

### Theme Scroll Structure

```json
{
  "key": "/ui/theme/default",
  "type": "ui/theme@v1",
  "metadata": {
    "kingdom": "ui",
    "class": "theme"
  },
  "data": {
    "name": "ScrollOS Default",
    "mode": "light",

    "colors": {
      "primary": "#6366F1",
      "primaryVariant": "#4F46E5",
      "secondary": "#EC4899",
      "background": "#FFFFFF",
      "surface": "#F9FAFB",
      "error": "#EF4444",
      "onPrimary": "#FFFFFF",
      "onSecondary": "#FFFFFF",
      "onBackground": "#111827",
      "onSurface": "#374151",
      "onError": "#FFFFFF",
      "border": "#E5E7EB",
      "divider": "#F3F4F6"
    },

    "typography": {
      "fontFamily": "Inter",
      "heading": {
        "large": {"size": 32, "weight": 700, "height": 1.2},
        "medium": {"size": 24, "weight": 600, "height": 1.3},
        "small": {"size": 20, "weight": 600, "height": 1.4}
      },
      "body": {
        "large": {"size": 18, "weight": 400, "height": 1.5},
        "medium": {"size": 16, "weight": 400, "height": 1.5},
        "small": {"size": 14, "weight": 400, "height": 1.5}
      },
      "caption": {"size": 12, "weight": 400, "height": 1.4},
      "button": {"size": 14, "weight": 600, "height": 1, "letterSpacing": 0.5}
    },

    "spacing": {
      "xs": 4,
      "sm": 8,
      "md": 16,
      "lg": 24,
      "xl": 32,
      "xxl": 48
    },

    "radius": {
      "none": 0,
      "sm": 4,
      "md": 8,
      "lg": 12,
      "xl": 16,
      "full": 9999
    },

    "shadows": {
      "none": [],
      "sm": [{"x": 0, "y": 1, "blur": 2, "color": "rgba(0,0,0,0.05)"}],
      "md": [{"x": 0, "y": 4, "blur": 6, "color": "rgba(0,0,0,0.1)"}],
      "lg": [{"x": 0, "y": 10, "blur": 15, "color": "rgba(0,0,0,0.1)"}]
    }
  }
}
```

### Dark Theme

```json
{
  "key": "/ui/theme/dark",
  "type": "ui/theme@v1",
  "data": {
    "name": "ScrollOS Dark",
    "mode": "dark",
    "extends": "/ui/theme/default",

    "colors": {
      "background": "#111827",
      "surface": "#1F2937",
      "onBackground": "#F9FAFB",
      "onSurface": "#E5E7EB",
      "border": "#374151",
      "divider": "#1F2937"
    }
  }
}
```

### Theme Resolution

```dart
class ScrollTheme {
  final Scroll themeScroll;
  final Scroll? baseTheme;

  Color color(String name) {
    final hex = _resolve(['colors', name]);
    return _parseColor(hex);
  }

  TextStyle textStyle(String path) {
    // path: "heading.large" or "body.medium"
    final parts = path.split('.');
    final data = _resolve(['typography', ...parts]);
    return TextStyle(
      fontSize: data['size']?.toDouble(),
      fontWeight: _fontWeight(data['weight']),
      height: data['height']?.toDouble(),
      letterSpacing: data['letterSpacing']?.toDouble(),
    );
  }

  double spacing(String size) {
    return _resolve(['spacing', size])?.toDouble() ?? 16;
  }

  BorderRadius radius(String size) {
    final value = _resolve(['radius', size])?.toDouble() ?? 8;
    return BorderRadius.circular(value);
  }

  dynamic _resolve(List<String> path) {
    // Try current theme first
    var value = _getPath(themeScroll.data, path);
    if (value != null) return value;

    // Fall back to base theme
    if (baseTheme != null) {
      return _getPath(baseTheme!.data, path);
    }

    return null;
  }
}
```

### Theme Provider Widget

```dart
class ScrollThemeProvider extends StatelessWidget {
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollBuilder(
      path: '/ui/theme/current',
      builder: (context, currentScroll) {
        final themePath = currentScroll?.data['ref'] ?? '/ui/theme/default';

        return ScrollBuilder(
          path: themePath,
          builder: (context, themeScroll) {
            if (themeScroll == null) {
              return child; // Use Flutter defaults
            }

            final scrollTheme = ScrollTheme(themeScroll);
            final materialTheme = scrollTheme.toMaterialTheme();

            return Theme(
              data: materialTheme,
              child: _ScrollThemeScope(
                theme: scrollTheme,
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
```

### Style References in Blocks

```json
{
  "block": "text",
  "content": "Hello",
  "style": "heading.large"
}

{
  "block": "stack",
  "padding": {"all": "md"},
  "gap": "sm",
  "children": [...]
}

{
  "block": "action",
  "style": "primary",
  "radius": "lg"
}
```

## Acceptance Criteria

- [ ] Theme scroll schema defined
- [ ] `ScrollTheme` class for resolution
- [ ] Theme inheritance (`extends` field)
- [ ] Color parsing (hex, rgba, named)
- [ ] Typography scale resolution
- [ ] Spacing scale resolution
- [ ] Radius and shadow scales
- [ ] `ScrollThemeProvider` widget
- [ ] Theme switching via `/ui/theme/current`
- [ ] Block builders use theme values
- [ ] Material theme generation
- [ ] Tests for theme resolution

## Files to Create

```
lib/
  src/
    theme/
      scroll_theme.dart
      theme_provider.dart
      color_parser.dart
      typography.dart
      default_theme.dart
```

## Related

- #005 Block Schema
- #006 Block Renderer
