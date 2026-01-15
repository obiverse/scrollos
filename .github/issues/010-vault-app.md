# [P4] Vault App - First Surface

**Phase:** 4 - App Shell
**Priority:** Medium
**Labels:** `app`, `vault`, `phase-4`

## Context

The Vault is the first real application surface built on ScrollOS. It's an encrypted notes app that demonstrates the full stack: blocks rendering scrolls, shell navigation, and encrypted storage.

## Specification

### Vault Scrolls

```json
// Note
{
  "key": "/vault/notes/note_abc123",
  "type": "vault/note@v1",
  "metadata": {
    "kingdom": "content",
    "class": "note",
    "createdAt": 1705312800000,
    "updatedAt": 1705316400000,
    "version": 3
  },
  "data": {
    "title": "Meeting Notes",
    "content": "# Discussion Points\n\n- Item 1\n- Item 2",
    "tags": ["work", "meetings"],
    "pinned": false
  }
}

// Folder (optional organization)
{
  "key": "/vault/folders/folder_xyz",
  "type": "vault/folder@v1",
  "data": {
    "name": "Work",
    "icon": "folder",
    "color": "#6366F1"
  }
}
```

### Note List Screen

```json
{
  "key": "/ui/screens/vault",
  "type": "ui/screen@v1",
  "data": {
    "title": "Vault",
    "showBottomNav": true,
    "slots": {
      "appBarActions": {
        "block": "stack",
        "direction": "horizontal",
        "children": [
          {
            "block": "action",
            "icon": "search",
            "style": "icon",
            "emit": {"path": "/ui/nav/push", "data": {"screen": "/ui/screens/vault-search"}}
          },
          {
            "block": "action",
            "icon": "add",
            "style": "icon",
            "emit": {"path": "/vault/actions/create"}
          }
        ]
      },
      "content": {
        "block": "scroll",
        "child": {
          "block": "stack",
          "padding": {"all": "md"},
          "gap": "sm",
          "children": [
            {
              "block": "condition",
              "when": {"path": "/vault/notes", "op": "empty"},
              "then": {"ref": "/ui/blocks/vault-empty"},
              "else": {
                "block": "repeat",
                "source": "/vault/notes",
                "filter": {"deleted": false},
                "sort": {"field": "metadata.updatedAt", "order": "desc"},
                "as": "note",
                "render": {"ref": "/ui/blocks/note-card"}
              }
            }
          ]
        }
      }
    }
  }
}
```

### Note Card Block

```json
{
  "key": "/ui/blocks/note-card",
  "type": "ui/block@v1",
  "data": {
    "block": "action",
    "emit": {"path": "/ui/nav/push", "data": {"screen": "/ui/screens/note", "params": {"id": "{{note.key}}"}}},
    "child": {
      "block": "stack",
      "padding": {"all": "md"},
      "radius": "md",
      "background": "surface",
      "children": [
        {
          "block": "stack",
          "direction": "horizontal",
          "children": [
            {"block": "text", "content": "{{note.data.title}}", "style": "body.large"},
            {"block": "space", "flex": 1},
            {
              "block": "condition",
              "when": {"path": "{{note.data.pinned}}", "equals": true},
              "then": {"block": "image", "src": "icon:pin", "width": 16}
            }
          ]
        },
        {"block": "space", "height": "xs"},
        {"block": "text", "content": "{{note.data.preview}}", "style": "body.small", "maxLines": 2},
        {"block": "space", "height": "sm"},
        {"block": "text", "content": "{{note.metadata.updatedAt | relativeTime}}", "style": "caption"}
      ]
    }
  }
}
```

### Note Editor Screen

```json
{
  "key": "/ui/screens/note",
  "type": "ui/screen@v1",
  "data": {
    "title": "{{note.data.title}}",
    "showBottomNav": false,
    "params": ["id"],
    "slots": {
      "appBarActions": {
        "block": "stack",
        "direction": "horizontal",
        "children": [
          {
            "block": "action",
            "icon": "{{note.data.pinned ? 'pin_off' : 'pin'}}",
            "emit": {"path": "/vault/actions/togglePin", "data": {"id": "{{params.id}}"}}
          },
          {
            "block": "action",
            "icon": "delete",
            "emit": {"path": "/ui/overlay/show", "data": {"ref": "/ui/blocks/delete-confirm"}}
          }
        ]
      },
      "content": {
        "block": "stack",
        "padding": {"all": "md"},
        "children": [
          {
            "block": "input",
            "bind": "{{params.id}}.data.title",
            "style": "heading.medium",
            "hint": "Title",
            "autosave": true
          },
          {"block": "space", "height": "md"},
          {
            "block": "input",
            "bind": "{{params.id}}.data.content",
            "type": "multiline",
            "hint": "Start writing...",
            "autosave": true,
            "flex": 1
          }
        ]
      }
    }
  }
}
```

### Vault Actions

```dart
// Create note
shell.put('/vault/actions/create', {});
// Processor:
// 1. Generate ID: note_${uuid}
// 2. Create scroll at /vault/notes/{id}
// 3. Navigate to editor

// Delete note
shell.put('/vault/actions/delete', {'id': 'note_abc123'});
// Processor:
// 1. Mark scroll as deleted
// 2. Navigate back

// Toggle pin
shell.put('/vault/actions/togglePin', {'id': 'note_abc123'});
// Processor:
// 1. Read note
// 2. Toggle pinned field
// 3. Write back

// Search
shell.put('/vault/actions/search', {'query': 'meeting'});
// Processor:
// 1. List /vault/notes
// 2. Filter by title/content match
// 3. Write results to /ui/search/results
```

### Empty State

```json
{
  "key": "/ui/blocks/vault-empty",
  "type": "ui/block@v1",
  "data": {
    "block": "stack",
    "align": "center",
    "justify": "center",
    "padding": {"all": "xl"},
    "children": [
      {"block": "image", "src": "asset:empty_vault", "width": 120},
      {"block": "space", "height": "lg"},
      {"block": "text", "content": "Your vault is empty", "style": "heading.small"},
      {"block": "text", "content": "Create your first note", "style": "body"},
      {"block": "space", "height": "lg"},
      {
        "block": "action",
        "label": "Create Note",
        "style": "primary",
        "emit": {"path": "/vault/actions/create"}
      }
    ]
  }
}
```

## Acceptance Criteria

- [ ] Notes stored encrypted at `/vault/notes/*`
- [ ] Note list renders from scrolls
- [ ] Note creation works
- [ ] Note editing with autosave
- [ ] Note deletion (soft delete)
- [ ] Pin/unpin notes
- [ ] Search notes by title/content
- [ ] Empty state when no notes
- [ ] Relative time formatting
- [ ] Preview text truncation
- [ ] All UI rendered from blocks
- [ ] Tests cover CRUD operations

## Files to Create

```
lib/
  src/
    vault/
      vault_processor.dart
      note_actions.dart
    screens/
      vault/
        list.json
        editor.json
        search.json
    blocks/
      vault/
        note_card.json
        empty_state.json
        delete_confirm.json
```

## Related

- #001 Keychain Namespace (encryption)
- #006 Block Renderer
- #009 App Shell (navigation)
