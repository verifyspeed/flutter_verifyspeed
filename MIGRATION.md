# From 0.0.x to 2.0

Version 2.0 is built on the new VerifySpeed SDKs. Calls return their result instead of using callbacks, and every error has the same type. There are no processors anymore: every call is on `VerifySpeed.instance`.

The old calls no longer compile, so the analyzer shows you each place to change.

## Your project

- Flutter 3.44 or later is required.
- **Android:** if you added the JitPack repository only for VerifySpeed, remove it.
- **iOS:** set the minimum version of your app to iOS 15.
- **iOS:** add `whatsapp`, `tg` and `viber` to `LSApplicationQueriesSchemes`, see the [README](README.md#install).

## Your backend

This is only for the code methods. Your backend sends the `phoneNumber` when it [creates the verification](https://doc.verifyspeed.com/docs/Integrations/backend/rest-api-endpoints), and the code is sent to the user at that moment. So your app gives the phone number to your backend, together with the `methodName`.

If your backend already does this, there is nothing to change.

## Your code

| 0.0.x | 2.0 |
|---|---|
| `setClientKey(key)`, then `initialize()` | `initialize(clientKey: key)` |
| `VerifySpeedModel` with `MethodModel`s | A list of `VerifySpeedMethod`. Its values are never null |
| `initializeDeepLinkProcessor(redirectToStore: ...)` | Remove it. Pass `redirectToStore` to `verifyWithDeepLink` |
| `verifyPhoneNumberWithDeepLink(...)` with callbacks | `verifyWithDeepLink(...)` returns the token |
| `notifyOnResumed()` | Remove it. The package notices by itself that the user is back |
| `initializeOtpProcessor()` | Remove it |
| `verifyPhoneNumberWithOtp(...)` | Remove it, see [your backend](#your-backend) |
| `validateOtp(...)` with callbacks | `validateOtp(...)` returns the token |
| `checkInterruptedSession(onSuccess: ...)` | `checkInterruptedSession()` returns completed, pending or not found |
| `VerifySpeedError` | `VerifySpeedException`. Every failed call throws it |
| `notFoundVerificationMethod`, `invalidPhoneNumber`, `activeSessionNotFound` | These error types are removed. See the [new types](README.md#errors) |

New in 2.0: `cancel`, `onPending`, `setCrashReporting` and `nativeSdkVersion`.

### Methods

Before:

```dart
VerifySpeed.instance.setClientKey('YOUR_CLIENT_KEY');

final model = await VerifySpeed.instance.initialize();
final methods = model?.availableMethods ?? [];
```

After:

```dart
final methods = await VerifySpeed.instance.initialize(
  clientKey: 'YOUR_CLIENT_KEY',
);
```

### Message

Before:

```dart
final processor = VerifySpeed.instance.initializeDeepLinkProcessor();

await processor.verifyPhoneNumberWithDeepLink(
  deepLink: deepLink,
  verificationKey: verificationKey,
  onSuccess: (token) => sendToBackend(token),
  onFailure: (error) => showError(error),
);

// When the app is resumed:
await processor.notifyOnResumed();
```

After:

```dart
try {
  final token = await VerifySpeed.instance.verifyWithDeepLink(
    deepLink: deepLink,
    verificationKey: verificationKey,
  );

  await sendToBackend(token);
} on VerifySpeedException catch (error) {
  if (error.type != .cancelled) showError(error);
}
```

If you have a `WidgetsBindingObserver` only for `notifyOnResumed`, remove it too.

The error `cancelled` is new. You get it when your app cancels the verification or starts another one, so there is nothing to show.

Also call `cancel(verificationKey: verificationKey)` when the user leaves your screen.

### Code

Before:

```dart
final processor = VerifySpeed.instance.initializeOtpProcessor();

await processor.verifyPhoneNumberWithOtp(
  phoneNumber: phoneNumber,
  verificationKey: verificationKey,
);

await processor.validateOtp(
  otpCode: code,
  verificationKey: verificationKey,
  onSuccess: (token) => sendToBackend(token),
  onFailure: (error) => showError(error),
);
```

After. The code was sent when your backend created the verification:

```dart
try {
  final token = await VerifySpeed.instance.validateOtp(
    otpCode: code,
    verificationKey: verificationKey,
  );

  await sendToBackend(token);
} on VerifySpeedException catch (error) {
  showError(error);
}
```

### After a restart

Before:

```dart
await VerifySpeed.instance.checkInterruptedSession(
  onSuccess: (token) => sendToBackend(token),
);
```

After:

```dart
switch (await VerifySpeed.instance.checkInterruptedSession()) {
  case InterruptedSessionCompleted(:final token):
    await sendToBackend(token);
  case InterruptedSessionPending():
    // The message has not arrived yet. This call checks only once,
    // so call it again after a few seconds.
    showStatus('Not finished yet');
  case InterruptedSessionNotFound():
    break;
}
```

The [README](README.md#if-the-app-was-closed) has the complete version, which asks again until there is a result.
