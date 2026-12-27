import 'package:flutter/foundation.dart';
import 'package:flutter_verifyspeed_plugin/flutter_verifyspeed_plugin.dart';

/// Verifies phone numbers with VerifySpeed.
///
/// Your backend creates each verification with your server key and gives the app
/// a verification key, and a deep link for the message methods. The app finishes
/// the verification and gets a token, which your backend exchanges for the
/// verified phone number. Never put the server key in the app.
///
/// Every failed call throws a [VerifySpeedException].
class VerifySpeed {
  const VerifySpeed._(this._plugin);

  /// Creates an instance that uses [plugin], for the tests of this package.
  @visibleForTesting
  const VerifySpeed.forTesting(VerifySpeedPlugin plugin) : this._(plugin);

  /// The instance for your app.
  static final VerifySpeed instance = VerifySpeed._(VerifySpeedPlugin.instance);

  final VerifySpeedPlugin _plugin;

  /// Loads the verification methods that are available for your client key.
  ///
  /// Show the `displayName` of a method to the user, and send its `methodName`
  /// to your backend.
  Future<List<VerifySpeedMethod>> initialize({required String clientKey}) =>
      _plugin.initialize(clientKey: clientKey);

  /// Verifies by message: opens the messenger, where the user sends a prepared
  /// message. Returns the token for your backend after the user came back.
  ///
  /// [deepLink] and [verificationKey] come from your backend.
  ///
  /// If the messenger is not installed, this fails with
  /// [VerifySpeedErrorType.appNotInstalled]. With [redirectToStore], its store
  /// page is opened too. The user has to start again after installing it.
  ///
  /// [onPending] is called when the user is back but the message has not arrived
  /// yet. It can be called more than once, and a result still follows.
  ///
  /// Only one message verification can run at a time. A new one ends the
  /// previous one with [VerifySpeedErrorType.cancelled], which is not an error
  /// to show.
  ///
  /// Call it again with the same [deepLink] and [verificationKey] to open the
  /// messenger again, for example if the user closed it too early. This does not
  /// give more time.
  ///
  /// The user must send the message and also come back to your app within 5
  /// minutes. After them there is no token, even if the message arrived.
  ///
  /// You get the token only once, so keep it until your backend has accepted it.
  ///
  /// If the user does not come back from the messenger, there is no result. So
  /// offer a way to give up, and call [cancel] there.
  Future<String> verifyWithDeepLink({
    required String deepLink,
    required String verificationKey,
    bool redirectToStore = true,
    void Function()? onPending,
  }) => _plugin.verifyWithDeepLink(
    deepLink: deepLink,
    onPending: onPending,
    verificationKey: verificationKey,
    redirectToStore: redirectToStore,
  );

  /// Checks the code that the user received, and returns the token for your
  /// backend.
  ///
  /// The code is sent to the user when your backend creates the verification.
  /// Pass [otpCode] as the user typed it.
  Future<String> validateOtp({
    required String otpCode,
    required String verificationKey,
  }) => _plugin.validateOtp(otpCode: otpCode, verificationKey: verificationKey);

  /// Continues a message verification that was interrupted, for example because
  /// the system closed the app while the user was in the messenger.
  ///
  /// Call it when your app starts, and after [verifyWithDeepLink] failed with
  /// `network`, `server`, `rateLimited` or `interrupted`. A verification can be
  /// continued for 5 minutes after its start.
  ///
  /// It checks only once. So call it again after a few seconds while the result
  /// is [InterruptedSessionPending], and only while your app is on the screen.
  ///
  /// After you got the token, the next call gives [InterruptedSessionNotFound].
  Future<InterruptedSession> checkInterruptedSession() =>
      _plugin.checkInterruptedSession();

  /// Stops a message verification, so that it can not be continued later. Its
  /// [verifyWithDeepLink] call fails with [VerifySpeedErrorType.cancelled].
  ///
  /// Pass the [verificationKey] when the user leaves your screen: then a newer
  /// verification is not stopped by mistake. Without it, any message
  /// verification is stopped, for example when the user signs out.
  ///
  /// Does not stop [validateOtp].
  Future<void> cancel({String? verificationKey}) =>
      _plugin.cancel(verificationKey: verificationKey);

  /// Turns the crash reports of VerifySpeed on or off. They are on by default,
  /// and never contain phone numbers, codes, keys or tokens.
  ///
  /// To turn them off, call this each time your app starts. Before `runApp`, call
  /// `WidgetsFlutterBinding.ensureInitialized()` first.
  Future<void> setCrashReporting(bool enabled) =>
      _plugin.setCrashReporting(enabled);

  /// The version of the VerifySpeed SDK for this platform. Send it along when
  /// you ask VerifySpeed for help.
  Future<String> nativeSdkVersion() => _plugin.nativeSdkVersion();
}
