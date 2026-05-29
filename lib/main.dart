import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/ar_session_screen.dart';
import 'screens/permission_gate.dart';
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
      home: const _AppBootstrap(),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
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

    return const ArSessionScreen();
  }
}
