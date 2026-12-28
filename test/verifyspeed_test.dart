import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_verifyspeed/flutter_verifyspeed.dart';

import 'helpers/helpers.dart';

void main() {
  late FakeVerifySpeedPlugin plugin;
  late VerifySpeed verifySpeed;

  setUp(() {
    plugin = FakeVerifySpeedPlugin();
    verifySpeed = VerifySpeed.forTesting(plugin);
  });

  Future<String> verify({void Function()? onPending}) =>
      verifySpeed.verifyWithDeepLink(
        deepLink: 'link',
        onPending: onPending,
        verificationKey: 'key',
      );

  test('initialize passes the client key and returns the methods', () async {
    plugin.methods = const [
      VerifySpeedMethod(
        displayName: 'WhatsApp',
        methodName: 'whatsapp-message',
      ),
      VerifySpeedMethod(displayName: 'SMS', methodName: 'sms-otp'),
    ];

    expect(await verifySpeed.initialize(clientKey: 'client'), plugin.methods);
    expect(plugin.calls, [
      ['initialize', 'client'],
    ]);
  });

  group('verifyWithDeepLink', () {
    test('returns the token', () async {
      expect(await verify(), 'message-token');
    });

    test('passes its values and opens the store by default', () async {
      await verify();

      expect(plugin.calls, [
        ['verifyWithDeepLink', 'link', 'key', true],
      ]);
    });

    test('passes redirectToStore', () async {
      await verifySpeed.verifyWithDeepLink(
        deepLink: 'link',
        verificationKey: 'key',
        redirectToStore: false,
      );

      expect(plugin.calls, [
        ['verifyWithDeepLink', 'link', 'key', false],
      ]);
    });

    test('calls onPending each time', () async {
      var count = 0;

      await verify(onPending: () => count++);
      plugin.onPending?.call();
      plugin.onPending?.call();

      expect(count, 2);
    });
  });

  test('validateOtp passes its values and returns the token', () async {
    expect(
      await verifySpeed.validateOtp(otpCode: '12345', verificationKey: 'key'),
      'code-token',
    );
    expect(plugin.calls, [
      ['validateOtp', '12345', 'key'],
    ]);
  });

  group('checkInterruptedSession returns', () {
    test('a completed session', () async {
      plugin.session = const InterruptedSessionCompleted(
        token: 'token',
        verificationKey: 'key',
      );

      expect(await verifySpeed.checkInterruptedSession(), plugin.session);
    });

    test('a pending session', () async {
      plugin.session = InterruptedSessionPending(
        deepLink: 'link',
        expiresAt: DateTime(2100),
        methodName: 'whatsapp-message',
        verificationKey: 'key',
      );

      expect(await verifySpeed.checkInterruptedSession(), plugin.session);
    });

    test('nothing to continue', () async {
      expect(
        await verifySpeed.checkInterruptedSession(),
        const InterruptedSessionNotFound(),
      );
    });

    test('its result after one check', () async {
      await verifySpeed.checkInterruptedSession();

      expect(plugin.calls, [
        ['checkInterruptedSession'],
      ]);
    });
  });

  test('cancel passes the key, or null for any verification', () async {
    await verifySpeed.cancel(verificationKey: 'key');
    await verifySpeed.cancel();

    expect(plugin.calls, [
      ['cancel', 'key'],
      ['cancel', null],
    ]);
  });

  test('setCrashReporting passes its value', () async {
    await verifySpeed.setCrashReporting(false);
    await verifySpeed.setCrashReporting(true);

    expect(plugin.calls, [
      ['setCrashReporting', false],
      ['setCrashReporting', true],
    ]);
  });

  test('nativeSdkVersion returns the version', () async {
    expect(await verifySpeed.nativeSdkVersion(), '2.0.0');
  });

  group('an error reaches the caller of', () {
    const error = VerifySpeedException(
      type: VerifySpeedErrorType.network,
      message: 'text',
    );

    final calls = <String, Future<Object?> Function()>{
      'initialize': () => verifySpeed.initialize(clientKey: 'client'),
      'verifyWithDeepLink': () => verify(),
      'validateOtp': () =>
          verifySpeed.validateOtp(otpCode: '1', verificationKey: 'key'),
      'checkInterruptedSession': () => verifySpeed.checkInterruptedSession(),
      'cancel': () => verifySpeed.cancel(),
      'setCrashReporting': () => verifySpeed.setCrashReporting(false),
      'nativeSdkVersion': () => verifySpeed.nativeSdkVersion(),
    };

    for (final MapEntry(key: name, value: call) in calls.entries) {
      test(name, () async {
        plugin.error = error;

        await expectLater(call(), throwsA(same(error)));
      });
    }
  });

  test('instance uses the real plugin', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    // There is no native side in a test, so the plugin reports an error.
    await expectLater(
      VerifySpeed.instance.nativeSdkVersion(),
      throwsA(
        isA<VerifySpeedException>().having(
          (error) => error.type,
          'type',
          VerifySpeedErrorType.unknown,
        ),
      ),
    );
  });

  test('an app can use its own fake', () async {
    final VerifySpeed fake = _AppFake();

    expect(await fake.nativeSdkVersion(), 'fake');
  });
}

class _AppFake implements VerifySpeed {
  @override
  Future<String> nativeSdkVersion() async => 'fake';

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
