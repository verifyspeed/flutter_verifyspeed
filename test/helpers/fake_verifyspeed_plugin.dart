import 'package:flutter_verifyspeed_plugin/flutter_verifyspeed_plugin.dart';

class FakeVerifySpeedPlugin implements VerifySpeedPlugin {
  final List<List<Object?>> calls = [];

  VerifySpeedException? error;
  List<VerifySpeedMethod> methods = [];
  InterruptedSession session = const InterruptedSessionNotFound();
  void Function()? onPending;

  Future<T> _answer<T>(List<Object?> call, T value) async {
    final error = this.error;

    calls.add(call);

    if (error != null) throw error;

    return value;
  }

  @override
  Future<List<VerifySpeedMethod>> initialize({required String clientKey}) =>
      _answer(['initialize', clientKey], methods);

  @override
  Future<String> verifyWithDeepLink({
    required String deepLink,
    required String verificationKey,
    bool redirectToStore = true,
    void Function()? onPending,
  }) {
    this.onPending = onPending;

    return _answer([
      'verifyWithDeepLink',
      deepLink,
      verificationKey,
      redirectToStore,
    ], 'message-token');
  }

  @override
  Future<String> validateOtp({
    required String otpCode,
    required String verificationKey,
  }) => _answer(['validateOtp', otpCode, verificationKey], 'code-token');

  @override
  Future<InterruptedSession> checkInterruptedSession() =>
      _answer(['checkInterruptedSession'], session);

  @override
  Future<void> cancel({String? verificationKey}) =>
      _answer(['cancel', verificationKey], null);

  @override
  Future<void> setCrashReporting(bool enabled) =>
      _answer(['setCrashReporting', enabled], null);

  @override
  Future<String> nativeSdkVersion() => _answer(['nativeSdkVersion'], '2.0.0');
}
