import 'package:flutter/material.dart';
import 'package:flutter_verifyspeed/flutter_verifyspeed.dart';
import 'package:flutter_verifyspeed_example/backend/backend.dart';
import 'package:flutter_verifyspeed_example/extensions/extensions.dart';
import 'package:flutter_verifyspeed_example/home/last_verification_card.dart';
import 'package:flutter_verifyspeed_example/home/methods_view.dart';
import 'package:flutter_verifyspeed_example/settings/keys.dart';
import 'package:flutter_verifyspeed_example/settings/settings_page.dart';
import 'package:flutter_verifyspeed_example/verification/verification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.keys,
    required this.verifySpeed,
    required this.createBackend,
    super.key,
  });

  final Keys keys;
  final VerifySpeed verifySpeed;
  final Backend Function(String serverKey) createBackend;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Keys _keys = widget.keys;
  late Backend _backend = widget.createBackend(_keys.server);

  bool _continuesLastVerification = true;

  Future<void> _openSettings() async {
    final keys = await Navigator.push(
      context,
      MaterialPageRoute<Keys>(
        builder: (_) =>
            SettingsPage(keys: _keys, verifySpeed: widget.verifySpeed),
      ),
    );

    if (keys == null || !mounted) return;

    setState(() {
      _keys = keys;
      _backend = widget.createBackend(keys.server);
    });
  }

  void _openAgain(InterruptedSessionPending session) {
    final method = session.method;

    if (method == null) return;

    _verify(
      method,
      interrupted: Verification(
        deepLink: session.deepLink,
        verificationKey: session.verificationKey,
        expiresAt: session.expiresAt,
      ),
    );
  }

  Future<void> _verify(
    VerifySpeedMethod method, {
    Verification? interrupted,
  }) async {
    setState(() => _continuesLastVerification = false);

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VerificationPage(
          method: method,
          backend: _backend,
          verifySpeed: widget.verifySpeed,
          interrupted: interrupted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('VerifySpeed example'),
      actions: [
        IconButton(
          tooltip: 'Settings',
          onPressed: _openSettings,
          icon: const Icon(Icons.settings),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_continuesLastVerification)
          LastVerificationCard(
            backend: _backend,
            onOpenAgain: _openAgain,
            verifySpeed: widget.verifySpeed,
          ),
        if (_keys.areMissing)
          FilledButton(
            onPressed: _openSettings,
            child: const Text('Add your keys'),
          )
        else
          MethodsView(
            key: ValueKey(_keys.client),
            clientKey: _keys.client,
            onSelected: _verify,
            verifySpeed: widget.verifySpeed,
          ),
      ],
    ),
  );
}
