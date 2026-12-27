import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_verifyspeed/flutter_verifyspeed.dart';
import 'package:flutter_verifyspeed_example/backend/backend.dart';
import 'package:flutter_verifyspeed_example/verification/verification_page.dart';
import 'package:flutter_verifyspeed_example/widgets/widgets.dart';

import 'helpers/helpers.dart';

void main() {
  const message = VerifySpeedMethod(
    displayName: 'WhatsApp',
    methodName: 'whatsapp-message',
  );
  const code = VerifySpeedMethod(displayName: 'SMS', methodName: 'sms-otp');

  late FakeBackend backend;
  late FakeVerifySpeed verifySpeed;

  setUp(() {
    backend = FakeBackend();
    verifySpeed = FakeVerifySpeed();
  });

  Future<void> open(WidgetTester tester, VerifySpeedMethod method) =>
      tester.pumpPage(
        VerificationPage(
          method: method,
          backend: backend,
          verifySpeed: verifySpeed,
        ),
      );

  Future<void> openMessenger(WidgetTester tester) async {
    await open(tester, message);
    await tester.tapText('Open WhatsApp');
  }

  Future<void> openCodeField(WidgetTester tester) async {
    backend.verification = const Verification(verificationKey: 'key');
    await open(tester, code);
    await tester.enterText(find.byType(TextField), '+12025550123');
    await tester.tapText('Send code');
  }

  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tapText('Verify');
  }

  group('message', () {
    testWidgets('a token leads to the verified phone number', (tester) async {
      await openMessenger(tester);

      expect(backend.created, [
        ['whatsapp-message', null],
      ]);
      expect(verifySpeed.links, ['whatsapp://send']);
      expect(find.text('Send the message, then come back'), findsOneWidget);

      verifySpeed.message.complete('token');
      await tester.settle();

      expect(backend.tokens, ['token']);
      expect(find.text('+12025550123'), findsOneWidget);
    });

    testWidgets('pending is shown', (tester) async {
      await openMessenger(tester);

      verifySpeed.onPending?.call();
      await tester.settle();

      expect(find.text('Waiting for your message'), findsOneWidget);
    });

    testWidgets('the messenger can be opened again while waiting', (
      tester,
    ) async {
      await openMessenger(tester);
      verifySpeed.onPending?.call();
      await tester.settle();
      await tester.tapText('Open WhatsApp again');

      expect(verifySpeed.links, ['whatsapp://send', 'whatsapp://send']);
      expect(backend.created, hasLength(1));
      expect(verifySpeed.cancelled, isEmpty);
      expect(find.text('Send the message, then come back'), findsOneWidget);

      verifySpeed.message.complete('token');
      await tester.settle();

      expect(backend.tokens, ['token']);
      expect(find.text('+12025550123'), findsOneWidget);
    });

    testWidgets('opening again after the time is over is explained', (
      tester,
    ) async {
      await openMessenger(tester);
      await tester.tapText('Open WhatsApp again');
      verifySpeed.failMessage(VerifySpeedErrorType.verificationTimedOut);
      await tester.settle();

      expect(find.textContaining('expired'), findsOneWidget);
      expect(find.text('Open WhatsApp'), findsOneWidget);
    });

    testWidgets('opening again ends the checks', (tester) async {
      verifySpeed.sessions = List.filled(9, pendingSession);
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.interrupted);
      await tester.settle();
      await tester.tapText('Open WhatsApp again');
      await tester.pump(const Duration(seconds: 10));

      expect(verifySpeed.checkCount, 1);
      expect(verifySpeed.links, hasLength(2));
    });

    testWidgets('the cancel button stops this verification without an error', (
      tester,
    ) async {
      await openMessenger(tester);
      await tester.tapText('Cancel');

      expect(verifySpeed.cancelled, ['key']);
      expect(find.text('Open WhatsApp'), findsOneWidget);
      expect(find.byType(ErrorText), findsNothing);
    });

    testWidgets('a token that comes after the cancel button is ignored', (
      tester,
    ) async {
      verifySpeed.isCancelTooLate = true;
      await openMessenger(tester);
      await tester.tapText('Cancel');
      verifySpeed.message.complete('token');
      await tester.settle();

      expect(backend.tokens, isEmpty);
      expect(find.text('Open WhatsApp'), findsOneWidget);
    });

    testWidgets('a verification that is cancelled elsewhere is no error', (
      tester,
    ) async {
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.cancelled);
      await tester.settle();

      expect(find.text('Open WhatsApp'), findsOneWidget);
      expect(find.byType(ErrorText), findsNothing);
    });

    testWidgets('leaving the page stops this verification', (tester) async {
      await openMessenger(tester);
      await tester.pumpWidget(const SizedBox());

      expect(verifySpeed.cancelled, ['key']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaving after the end stops nothing', (tester) async {
      await openMessenger(tester);
      verifySpeed.message.complete('token');
      await tester.settle();
      await tester.pumpWidget(const SizedBox());

      expect(verifySpeed.cancelled, isEmpty);
    });

    testWidgets('a missing messenger is explained', (tester) async {
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.appNotInstalled);
      await tester.settle();

      expect(find.textContaining('not installed'), findsOneWidget);
      expect(find.text('Open WhatsApp'), findsOneWidget);
    });

    testWidgets('an interrupted verification is continued', (tester) async {
      verifySpeed.sessions = [
        pendingSession,
        const InterruptedSessionCompleted(
          token: 'token',
          verificationKey: 'key',
        ),
      ];
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.interrupted);
      await tester.settle();

      expect(find.text('Waiting for your message'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.settle();

      expect(find.text('+12025550123'), findsOneWidget);
    });

    testWidgets('after a lost connection the user can check again', (
      tester,
    ) async {
      verifySpeed.sessions = const [
        InterruptedSessionCompleted(token: 'token', verificationKey: 'key'),
      ];
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.network);
      await tester.settle();

      expect(verifySpeed.checkCount, 0);

      await tester.tapText('Check again');

      expect(find.text('+12025550123'), findsOneWidget);
    });

    testWidgets('nothing to continue means that the time is over', (
      tester,
    ) async {
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.interrupted);
      await tester.settle();

      expect(find.textContaining('expired'), findsOneWidget);
      expect(find.text('Open WhatsApp'), findsOneWidget);
    });

    testWidgets('cancel also stops the checks', (tester) async {
      verifySpeed.sessions = List.filled(9, pendingSession);
      await openMessenger(tester);
      verifySpeed.failMessage(VerifySpeedErrorType.interrupted);
      await tester.settle();
      await tester.tapText('Cancel');
      await tester.pump(const Duration(seconds: 10));

      expect(verifySpeed.checkCount, 1);
      expect(find.byType(ErrorText), findsNothing);
    });

    testWidgets('a token is kept until the backend accepts it', (tester) async {
      await openMessenger(tester);
      backend.error = const BackendException('No connection');
      verifySpeed.message.complete('token');
      await tester.settle();

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Open WhatsApp'), findsNothing);

      backend.error = null;
      await tester.tapText('Try again');

      expect(backend.tokens, ['token', 'token']);
      expect(backend.created, hasLength(1));
      expect(find.text('Verified'), findsOneWidget);
    });

    testWidgets('a refusal of the backend is shown', (tester) async {
      backend.error = const BackendException('No balance');
      await openMessenger(tester);

      expect(find.text('No balance'), findsOneWidget);
      expect(verifySpeed.links, isEmpty);
    });
  });

  group('code', () {
    testWidgets('the code leads to the verified phone number', (tester) async {
      await openCodeField(tester);

      expect(backend.created, [
        ['sms-otp', '+12025550123'],
      ]);

      await enterCode(tester);

      expect(verifySpeed.codes, ['123456']);
      expect(find.text('Verified'), findsOneWidget);
    });

    testWidgets('a wrong code keeps the code field open', (tester) async {
      verifySpeed.codeError = const VerifySpeedException(
        type: VerifySpeedErrorType.invalidOtp,
        message: 'log',
      );
      await openCodeField(tester);
      await enterCode(tester);

      expect(find.text('123456'), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
      expect(find.byType(ErrorText), findsOneWidget);

      verifySpeed.codeError = null;
      await tester.tapText('Verify');

      expect(find.text('Verified'), findsOneWidget);
    });

    testWidgets('a used verification goes back to the start', (tester) async {
      verifySpeed.codeError = const VerifySpeedException(
        type: VerifySpeedErrorType.verificationNotActive,
        message: 'log',
      );
      await openCodeField(tester);
      await enterCode(tester);

      expect(find.text('Send code'), findsOneWidget);
    });
  });
}
