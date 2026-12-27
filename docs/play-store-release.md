# Releasing to Google Play

The workflow `.github/workflows/android-release.yml` checks the code, builds a
signed app bundle and uploads it to Google Play.

## One-time setup

1. **Pick a real application ID** (for example `com.yourname.letsdo`) in
   `android/app/build.gradle.kts` (`namespace` and `applicationId`). Play
   rejects `com.example.*`, and the workflow stops if it finds one. The ID
   cannot be changed after the first upload.
2. **Create the upload keystore** and keep a backup outside the repository:

   ```
   keytool -genkey -v -keystore upload-keystore.jks -storetype JKS \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

3. **Create the app in Play Console** and upload the first bundle by hand
   (Play's API cannot create an app or its first release). Turn on Play App
   Signing when asked. Fill in the store listing and the content forms.
4. **Create a service account** (Play Console, Setup, API access), give it
   release permission for this app, and download its JSON key.
5. **Add repository secrets** (GitHub, Settings, Secrets and variables, Actions):

   | Name | Value |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | `base64 -i upload-keystore.jks` |
   | `ANDROID_KEYSTORE_PASSWORD` | keystore password |
   | `ANDROID_KEY_ALIAS` | `upload` |
   | `ANDROID_KEY_PASSWORD` | key password |
   | `PLAY_SERVICE_ACCOUNT_JSON` | the whole JSON key file |

   And one repository **variable**: `ANDROID_PACKAGE_NAME` = the application ID.
6. **Create a GitHub environment** named `production` and add yourself as a
   required reviewer, so each upload waits for your approval.

## Releasing

1. Raise `version:` in `pubspec.yaml` (the part before `+` is the version
   shown in the store).
2. `git tag v1.0.1 && git push --tags`, or run the workflow by hand and choose
   a track. Tag pushes go to the `internal` track.
3. Approve the deploy job. Promote the build to production in Play Console.

The version code is the workflow run number, so it always goes up.
