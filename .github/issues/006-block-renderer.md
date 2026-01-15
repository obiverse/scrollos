# [P2.2] Block Renderer

**Phase:** 2 - Block System
**Priority:** High
**Labels:** `blocks`, `renderer`, `phase-2`

## Context

The Block Renderer transforms Scrolls into Widgets. It is intentionally dumb — all intelligence lives in the Scrolls. The renderer just maps block types to widget builders.

## Specification

### BlockRenderer Class

```dart
class BlockRenderer {
  final ScrollShell shell;
  final Map<String, BlockBuilder> _builders;
  final ThemeData theme;

  BlockRenderer({
    required this.shell,
    required this.theme,
    Map<String, BlockBuilder>? customBuilders,
  }) : _builders = {
    'stack': StackBlockBuilder(),
    'text': TextBlockBuilder(),
    'input': InputBlockBuilder(),
    'action': ActionBlockBuilder(),
    'image': ImageBlockBuilder(),
    'space': SpaceBlockBuilder(),
    'scroll': ScrollBlockBuilder(),
    'condition': ConditionBlockBuilder(),
    'repeat': RepeatBlockBuilder(),
    'slot': SlotBlockBuilder(),
    ...?customBuilders,
  };

  /// Render block from path
  Widget render(String path, {Map<String, dynamic>? context}) {
    return ScrollBuilder(
      path: path,
      builder: (ctx, scroll) {
        if (scroll == null) return const SizedBox.shrink();
        return renderScroll(scroll, context: context);
      },
    );
  }

  /// Render block from scroll
  Widget renderScroll(Scroll scroll, {Map<String, dynamic>? context}) {
    final blockType = scroll.data['block'] as String?;
    if (blockType == null) {
      return _errorWidget('Missing block type', scroll.key);
    }

    final builder = _builders[blockType];
    if (builder == null) {
      return _errorWidget('Unknown block type: $blockType', scroll.key);
    }

    return builder.build(scroll, this, context ?? {});
  }

  /// Render inline block definition
  Widget renderInline(Map<String, dynamic> data, {Map<String, dynamic>? context}) {
    // Handle ref
    if (data.containsKey('ref')) {
      return render(data['ref'] as String, context: context);
    }

    // Handle inline block
    final scroll = Scroll(
      key: '_inline/${DateTime.now().microsecondsSinceEpoch}',
      data: data,
    );
    return renderScroll(scroll, context: context);
  }
}
```

### BlockBuilder Interface

```dart
abstract interface class BlockBuilder {
  Widget build(Scroll scroll, BlockRenderer renderer, Map<String, dynamic> context);
}
```

### Example: TextBlockBuilder

```dart
class TextBlockBuilder implements BlockBuilder {
  @override
  Widget build(Scroll scroll, BlockRenderer renderer, Map<String, dynamic> context) {
    final data = scroll.data;
    final content = _interpolate(data['content'] as String?, context);
    final styleName = data['style'] as String? ?? 'body';

    final style = _resolveStyle(styleName, renderer.theme);
    final align = _resolveAlign(data['align'] as String?);
    final maxLines = data['maxLines'] as int?;
    final overflow = _resolveOverflow(data['overflow'] as String?);

    return Text(
      content ?? '',
      style: style,
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  String? _interpolate(String? template, Map<String, dynamic> context) {
    if (template == null) return null;
    return TemplateParser.interpolate(template, context);
  }
}
```

### Example: RepeatBlockBuilder

```dart
class RepeatBlockBuilder implements BlockBuilder {
  @override
  Widget build(Scroll scroll, BlockRenderer renderer, Map<String, dynamic> context) {
    final data = scroll.data;
    final source = data['source'] as String;
    final as_ = data['as'] as String? ?? 'item';
    final renderTemplate = data['render'] as Map<String, dynamic>;
    final emptyRef = data['empty'] as Map<String, dynamic>?;

    return ScrollListBuilder(
      prefix: source,
      builder: (ctx, scrolls) {
        // Apply filter
        var items = scrolls.where((s) => !s.isDeleted).toList();

        // Apply sort
        if (data['sort'] != null) {
          items = _sortItems(items, data['sort'] as Map<String, dynamic>);
        }

        // Empty state
        if (items.isEmpty && emptyRef != null) {
          return renderer.renderInline(emptyRef, context: context);
        }

        // Render list
        return Column(
          children: items.map((item) {
            final itemContext = {
              ...context,
              as_: item.toJson(),
            };
            return renderer.renderInline(renderTemplate, context: itemContext);
          }).toList(),
        );
      },
    );
  }
}
```

### Template Interpolation

```dart
class TemplateParser {
  static final _pattern = RegExp(r'\{\{([^}]+)\}\}');

  static String interpolate(String template, Map<String, dynamic> context) {
    return template.replaceAllMapped(_pattern, (match) {
      final path = match.group(1)!.trim();
      return _resolve(path, context)?.toString() ?? '';
    });
  }

  static dynamic _resolve(String path, Map<String, dynamic> context) {
    final parts = path.split('.');
    dynamic current = context;

    for (final part in parts) {
      if (current is Map) {
        current = current[part];
      } else {
        return null;
      }
    }

    return current;
  }
}
```

## Acceptance Criteria

- [ ] `BlockRenderer` class implemented
- [ ] All 10 block builders implemented
- [ ] Ref resolution works (`{"ref": "/path"}`)
- [ ] Inline blocks work
- [ ] Template interpolation (`{{path.to.value}}`)
- [ ] Context passed through render tree
- [ ] Error widgets for invalid blocks
- [ ] Theme integration for styles
- [ ] Custom block builders can be added
- [ ] Performance: no unnecessary rebuilds
- [ ] Tests for each block builder

## Files to Create

```
lib/
  src/
    blocks/
      renderer/
        block_renderer.dart
        block_builder.dart
      builders/
        stack_builder.dart
        text_builder.dart
        input_builder.dart
        action_builder.dart
        image_builder.dart
        space_builder.dart
        scroll_builder.dart
        condition_builder.dart
        repeat_builder.dart
        slot_builder.dart
```

## Related

- #005 Block Schema
- #007 Theme System
- #004 Flutter Integration
