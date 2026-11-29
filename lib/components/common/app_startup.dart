import 'package:flutter/material.dart';

/// Paint a first frame before initializing plugins, and never construct services
/// that require Firebase until its initialization succeeds.
class AppStartup extends StatefulWidget {
  const AppStartup({super.key, required this.initialize, required this.child});

  final Future<void> Function() initialize;
  final Widget child;

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  bool _ready = false;
  bool _failed = false;
  Future<void>? _initialization;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _failed = false);
    // Reuse pending initialization after a timeout rather than starting two
    // concurrent native Firebase initializations.
    final pending = _initialization ??= Future.sync(widget.initialize);
    try {
      await pending.timeout(const Duration(seconds: 20));
      if (mounted) setState(() => _ready = true);
    } catch (error, stack) {
      debugPrint('App initialization failed: $error\n$stack');
      pending.then(
        (_) {},
        onError: (Object error, StackTrace stack) {
          _initialization = null;
        },
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.child;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _failed
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('LankaQuest could not start'),
                        const SizedBox(height: 12),
                        const Text(
                          'Please check your connection and try again. '
                          'If this continues, restart the app.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _start,
                          child: const Text('Retry'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
      ),
    );
  }
}
