## 2.0.0-rc.1

Built on the new VerifySpeed SDKs for Android and iOS. See the [migration guide](https://github.com/verifyspeed/flutter_verifyspeed/blob/main/MIGRATION.md) for what to change in your app.

- Every call is on `VerifySpeed.instance`. It returns its result, and a failed call throws a `VerifySpeedException` with a `type` to decide by.
- `initialize` takes the client key and returns a list of `VerifySpeedMethod`. `setClientKey`, `VerifySpeedModel` and `MethodModel` are removed.
- `verifyWithDeepLink` replaces `DeepLinkProcessor`. It can open the messenger again for the same verification, and `onPending` tells that the message has not arrived yet.
- `validateOtp` replaces `OtpProcessor`. `verifyPhoneNumberWithOtp` is removed: your backend sends the phone number when it creates the verification.
- `checkInterruptedSession` tells whether a verification is completed, still pending or not found. A pending one has what you need for an "open again" button and a countdown.
- `notifyOnResumed` is removed: the package notices by itself that the user is back.
- New: `cancel`, `setCrashReporting` and `nativeSdkVersion`.
- Android: JitPack is not needed anymore.
- iOS: Swift Package Manager is supported, and CocoaPods still works.
- The example shows the whole flow, and works without a backend of your own.
- Requires Flutter 3.44, and iOS 15 or later.

## 0.0.28

- Update dependencies
- Improvement and bug fixes

## 0.0.27

- Update dependencies
- Improvement and bug fixes

## 0.0.26

- Update README

## 0.0.25

- BREAK CHANGES: Remove Dynamic OTP
- Improvement and bug fixes

## 0.0.23

- Update dependencies
- Improvement and bug fixes

## 0.0.22

- Improvement and bug fixes
- Update minSdk to 24

## 0.0.21

- Improvement and bug fixes

## 0.0.20

- Improvement and bug fixes

## 0.0.19

- Update Dependencies

## 0.0.18

- Improvement and bug fixes

## 0.0.17

- Improvement and bug fixes

## 0.0.16

- Improvement and bug fixes
- Add a method to clear cached session

## 0.0.15

- Improvement and bug fixes

## 0.0.14

- Improvement and bug fixes

## 0.0.13

- Update Documentation
- Improvement and bug fixes

## 0.0.12

- Update documentation

## 0.0.11

- Fix bug while validate otp in ios
- Improvement and bug

## 0.0.10

- Breaking change: Another way to verify phone number
- Improvement and bug fixes

## 0.0.9

- Improvement and bug fixes

## 0.0.8

- Improvement and bug fixes

## 0.0.7

- Improvement and bug fixes

## 0.0.6

- Improvement and bug fixes

## 0.0.5

- Export VerifySpeedErrorType

## 0.0.4

- Export VerifySpeedError

## 0.0.3

- Improvement and bug fixes

## 0.0.2

- Fix Bug while navigate to store

## 0.0.1

- initial release
