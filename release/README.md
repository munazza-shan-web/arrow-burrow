# Arrow Burrow release

Android application ID is `com.food.techtrafego`. This source revision uses version `1.0.1+2`. If the publisher has uploaded a build with version code 2 or higher, increase the version code in `pubspec.yaml` before submitting this build.

## Verify the publisher information

Fill in `assets/publisher.json` with the publisher’s approved name, monitored support email, effective date, and actual support-message handling policy. For the last field, cover who can access support messages, how they are safeguarded, how long they are retained and why, and how users can request deletion. Confirm the policy and terms with the publisher before distributing the app. Use the Privacy Policy, Terms and Conditions, and Contact Us links above the puzzle board to review the three pages in a preview build.

For a Google Play release, fill in `privacy-policy.html` with the same details, host it at a public HTTPS URL, and use that URL in Play Console. Review the Data safety form for the actual build and review any publisher or store practices that need separate disclosure.

## Configure Android signing

1. If this application ID has already been distributed, use the appropriate existing key. For direct APK updates, use the key that signed the installed APK. For a Play App Bundle using Play App Signing, use the registered upload key. Have the publisher confirm which key applies before building.
2. For a first release with no existing signing key, create one locally with `keytool` and store the keystore and passwords securely. [Flutter's Android signing instructions](https://docs.flutter.dev/deployment/android#sign-the-app) include the Windows command.
3. Copy `android/key.properties.example` to `android/key.properties`. Fill in the keystore path, alias and passwords on the signing machine. Keep the keystore and filled-in properties file private.

If your existing Windows project uses the locally downloaded Gradle 8.14.3 ZIP, copy its configured `android/gradle/wrapper/gradle-wrapper.properties` into this extracted project before building.

## Build on Windows

From the folder containing `pubspec.yaml`, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\release\build-release.ps1
```

The signed APK is generated at `build\app\outputs\flutter-apk\app-release.apk`. To build an Android App Bundle for Play Console, add `-Format appbundle` to the command. Install the resulting APK on an Android device and confirm the launcher icon, all three information screens, the support email copy action, and a complete gameplay session before delivery.
