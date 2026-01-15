# [P2.1] Block Schema

**Phase:** 2 - Block System
**Priority:** High
**Labels:** `blocks`, `schema`, `phase-2`

## Context

Blocks are the atoms of UI in ScrollOS. Like Notion's blocks, but everything is a Scroll. This issue defines the schema for block scrolls.

## Specification

### Block Scroll Structure

```dart
// Type: ui/block@v1
{
  "key": "/ui/blocks/{id}",
  "type": "ui/block@v1",
  "metadata": {
    "kingdom": "ui",
    "class": "block"
  },
  "data": {
    "block": "stack|text|input|action|image|space|scroll|condition|repeat|slot",
    // Block-specific properties...
  }
}
```

### The 10 Block Types

#### 1. Stack
```json
{
  "block": "stack",
  "direction": "vertical|horizontal",
  "align": "start|center|end|stretch",
  "justify": "start|center|end|spaceBetween|spaceAround|spaceEvenly",
  "gap": 8,
  "padding": {"all": 16},
  "children": [
    {"ref": "/ui/blocks/child1"},
    {"block": "text", "content": "Inline block"}
  ]
}
```

#### 2. Text
```json
{
  "block": "text",
  "content": "Hello World",
  "style": "heading.large|body|caption|...",
  "align": "left|center|right",
  "maxLines": 2,
  "overflow": "ellipsis|clip|fade"
}
```

#### 3. Input
```json
{
  "block": "input",
  "bind": "/ui/form/email",
  "label": "Email",
  "hint": "Enter your email",
  "type": "text|email|password|number|multiline",
  "validation": {
    "required": true,
    "pattern": "^[\\w-\\.]+@[\\w-]+\\.[a-z]{2,}$"
  }
}
```

#### 4. Action
```json
{
  "block": "action",
  "label": "Submit",
  "icon": "check",
  "style": "primary|secondary|text|icon",
  "emit": {
    "path": "/ui/events/submit",
    "data": {"form": "/ui/form"}
  },
  "disabled": {"when": "/ui/form/valid", "equals": false}
}
```

#### 5. Image
```json
{
  "block": "image",
  "src": "/assets/logo.png|https://...|data:image/...",
  "alt": "Logo",
  "width": 100,
  "height": 100,
  "fit": "contain|cover|fill|fitWidth|fitHeight"
}
```

#### 6. Space
```json
{
  "block": "space",
  "width": 16,
  "height": 16,
  "flex": 1,
  "divider": true
}
```

#### 7. Scroll (Scrollable region)
```json
{
  "block": "scroll",
  "direction": "vertical|horizontal",
  "child": {"ref": "/ui/blocks/content"},
  "padding": {"all": 16}
}
```

#### 8. Condition
```json
{
  "block": "condition",
  "when": {
    "path": "/identity/session",
    "op": "exists|equals|contains|gt|lt",
    "value": true
  },
  "then": {"ref": "/ui/blocks/dashboard"},
  "else": {"ref": "/ui/blocks/login"}
}
```

#### 9. Repeat
```json
{
  "block": "repeat",
  "source": "/vault/notes",
  "as": "note",
  "filter": {"deleted": false},
  "sort": {"field": "metadata.updatedAt", "order": "desc"},
  "empty": {"ref": "/ui/blocks/empty-state"},
  "render": {
    "block": "stack",
    "children": [
      {"block": "text", "content": "{{note.data.title}}"},
      {"block": "text", "content": "{{note.data.preview}}", "style": "caption"}
    ]
  }
}
```

#### 10. Slot
```json
{
  "block": "slot",
  "name": "header",
  "default": {"ref": "/ui/blocks/default-header"}
}
```

### Template Interpolation

```
{{scroll.key}}           → Scroll key
{{scroll.data.field}}    → Data field
{{scroll.metadata.version}} → Metadata field
{{item.data.title}}      → In repeat context
```

### Validation Rules

- `block` field is required
- Block-specific required fields per type
- Refs must start with `/`
- Template syntax validated at parse time

## Acceptance Criteria

- [ ] Block schema Dart classes defined
- [ ] All 10 block types specified
- [ ] JSON serialization/deserialization
- [ ] Schema validation with clear errors
- [ ] Template syntax parser
- [ ] Ref resolution logic
- [ ] Inline vs ref children supported
- [ ] Tests for each block type

## Files to Create

```
lib/
  src/
    blocks/
      schema/
        block.dart
        stack_block.dart
        text_block.dart
        input_block.dart
        action_block.dart
        image_block.dart
        space_block.dart
        scroll_block.dart
        condition_block.dart
        repeat_block.dart
        slot_block.dart
      template/
        parser.dart
        interpolation.dart
      validation/
        validator.dart
```

## Related

- #006 Block Renderer
- [VISION.md - Block Alphabet](../VISION.md)
