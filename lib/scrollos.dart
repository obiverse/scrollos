/// ScrollOS - Civil Computing Foundation
///
/// Everything is a Scroll. Five operations. Frozen. Never a sixth.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:scrollos/scrollos.dart';
///
/// void main() async {
///   final shell = await ScrollShell.boot(Genesis.default_);
///   runApp(ScrollProvider(shell: shell, child: MyApp()));
/// }
/// ```
///
/// ## Architecture
///
/// - **Shell**: The SSOT - get, put, ls, sub, close
/// - **Blocks**: UI primitives rendered from Scrolls
/// - **Keychain**: Sovereign key management
/// - **Genesis**: System configuration as a Scroll
library;

// Re-export 9S core
export 'package:nine_s/nine_s.dart';

// Shell (Phase 1)
// export 'src/shell/scroll_shell.dart';

// Keychain (Phase 1)
// export 'src/keychain/keychain_namespace.dart';

// Genesis (Phase 1)
// export 'src/genesis/genesis.dart';

// Flutter integration (Phase 1)
// export 'src/flutter/scroll_provider.dart';
// export 'src/flutter/scroll_builder.dart';

// Blocks (Phase 2)
// export 'src/blocks/schema/block.dart';
// export 'src/blocks/renderer/block_renderer.dart';

// Theme (Phase 2)
// export 'src/theme/scroll_theme.dart';
