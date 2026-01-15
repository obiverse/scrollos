import 'package:flutter/material.dart';
import 'package:nine_s/nine_s.dart';

void main() {
  runApp(const ScrollOSApp());
}

/// ScrollOS - Civil Computing Foundation
///
/// This is the entry point. Once Phase 1 is complete, it will boot from
/// a genesis scroll and render UI from block definitions.
///
/// For now, it displays a placeholder showing the 9S integration works.
class ScrollOSApp extends StatelessWidget {
  const ScrollOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScrollOS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Indigo
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const BootScreen(),
    );
  }
}

/// Temporary boot screen - will be replaced by block-rendered UI
class BootScreen extends StatefulWidget {
  const BootScreen({super.key});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  String _status = 'Initializing...';
  Scroll? _testScroll;

  @override
  void initState() {
    super.initState();
    _testNineS();
  }

  Future<void> _testNineS() async {
    try {
      // Test that 9S is working
      final ns = MemoryNamespace();

      // Write a test scroll
      final result = ns.write('/test/hello', {'message': 'ScrollOS is alive!'});

      if (result.isOk) {
        setState(() {
          _testScroll = result.value;
          _status = '9S Core: OK';
        });
      } else {
        setState(() {
          _status = 'Error: ${result.errorOrNull}';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.layers,
                      size: 80,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'ScrollOS',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Civil Computing Foundation',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _buildStatusCard(theme),
              const SizedBox(height: 16),
              _buildPhaseCard(theme),
              const Spacer(),
              Center(
                child: Text(
                  'Everything is a Scroll',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _status.contains('OK') ? Icons.check_circle : Icons.info,
                  color: _status.contains('OK')
                      ? Colors.green
                      : theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'System Status',
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(_status),
            if (_testScroll != null) ...[
              const SizedBox(height: 8),
              Text(
                'Test Scroll: ${_testScroll!.data['message']}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Development Roadmap',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            _buildPhaseItem('Phase 0: Project Setup', true),
            _buildPhaseItem('Phase 1: Foundation', false),
            _buildPhaseItem('Phase 2: Block System', false),
            _buildPhaseItem('Phase 3: Auth Flow', false),
            _buildPhaseItem('Phase 4: App Shell', false),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseItem(String label, bool complete) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_box : Icons.check_box_outline_blank,
            size: 18,
            color: complete ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              decoration: complete ? TextDecoration.lineThrough : null,
              color: complete ? Colors.grey : null,
            ),
          ),
        ],
      ),
    );
  }
}
