# Releasing a test build (block 18)

Atode goes to testers through Google Play's **internal testing** track: up to 100 people you invite by email, installed from the Play Store app, with no review wait. GitHub Actions builds the signed app bundle; you do the steps that need your accounts.

## One-time setup (about 30 minutes, plus Google's account check)

1. **Play developer account.** Sign up at [play.google.com/console](https://play.google.com/console) (one-off US$25 fee, and Google verifies your identity, which can take a few days).
2. **Create the app** in Play Console: name "Atode", app, free. Leave **Play App Signing** on (the default). Google then holds the real signing key, and the key below is only an *upload* key, which can be reset if it's ever lost.
3. **Make an upload key** on your own computer (needs Java, which comes with Android Studio):

   ```sh
   keytool -genkey -v -keystore atode-upload.jks -keyalg RSA -keysize 2048 \
     -validity 10000 -alias upload
   ```

   Pick a strong password and keep the file and password in your password manager. Never commit it.
4. **Add four secrets** in GitHub: Atode-Flutter → Settings → Secrets and variables → Actions → New repository secret.

   | Secret | Value |
   |---|---|
   | `ANDROID_UPLOAD_KEYSTORE_BASE64` | The output of `base64 -i atode-upload.jks` (macOS) or `base64 -w0 atode-upload.jks` (Linux) |
   | `ANDROID_UPLOAD_STORE_PASSWORD` | The keystore password |
   | `ANDROID_UPLOAD_KEY_ALIAS` | `upload` |
   | `ANDROID_UPLOAD_KEY_PASSWORD` | The key password (the same as the keystore password unless you chose another) |

## Each test build

1. In GitHub, open **Actions → Release build → Run workflow** on `main`. It runs the tests, then builds `app-release.aab`, signed with your upload key, with a new version code.
2. Download **atode-release-aab** from the finished run's Artifacts.
3. In Play Console: **Testing → Internal testing → Create new release**, upload the `.aab`, add a short note, and roll it out.
4. Under **Testers**, add your testers' emails and send them the opt-in link. They need an Android phone and the Google account you invited.

## Before the first upload, Play Console also asks for

- A privacy policy URL. It can say that Atode stores everything on the phone, has no accounts and sends nothing anywhere.
- The data safety form: no data collected or shared.
- Content rating and target audience questions, and the health apps declaration. Check Google's current health app rules first.

## On a laptop instead of CI

Put the keystore at `android/upload-keystore.jks` and create `android/key.properties` with the four values above (`storeFile=upload-keystore.jks`). Both are git-ignored. Then run `flutter build appbundle --release`.
