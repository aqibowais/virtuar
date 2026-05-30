import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/ar_session_screen.dart';
import 'screens/permission_gate.dart';
import 'screens/welcome_screen.dart';
import 'theme/virtuar_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VirtuarApp());
}

class VirtuarApp extends StatelessWidget {
  const VirtuarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Virtuar',
      debugShowCheckedModeBanner: false,
      theme: VirtuarTheme.dark(),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  bool _showWelcome = true;
  int _arSessionKey = 0;

  void _enterAr() {
    setState(() => _showWelcome = false);
  }

  void _exitAr() {
    setState(() {
      _showWelcome = true;
      _arSessionKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return WelcomeScreen(onStart: _enterAr);
    }
    return _ArBootstrap(
      key: ValueKey(_arSessionKey),
      onExit: _exitAr,
    );
  }
}

class _ArBootstrap extends StatefulWidget {
  const _ArBootstrap({
    super.key,
    required this.onExit,
  });

  final VoidCallback onExit;

  @override
  State<_ArBootstrap> createState() => _ArBootstrapState();
}

class _ArBootstrapState extends State<_ArBootstrap> {
  bool _checking = true;
  bool _cameraGranted = false;

  @override
  void initState() {
    super.initState();
    _ensureCamera();
  }

  Future<void> _ensureCamera() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _checking = false;
      _cameraGranted = status.isGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: VirtuarTheme.background,
        body: Center(
          child: CircularProgressIndicator(color: VirtuarTheme.accent),
        ),
      );
    }

    if (!_cameraGranted) {
      return PermissionGate(onRetry: _ensureCamera);
    }

    return ArSessionScreen(onExit: widget.onExit);
  }
}
