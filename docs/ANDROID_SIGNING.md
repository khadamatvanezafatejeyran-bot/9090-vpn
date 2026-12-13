# Android signing and version numbers

The app owner creates the upload keystore on a trusted local machine and keeps
an offline backup. Do not generate or share its private key through chat, the
repository, or a public CI log.

Keep the same keystore, alias, and passwords for every update. Android app
updates must be signed with the same certificate unless Play App Signing is
configured to manage the app-signing key.

When release signing is configured, store the following as protected GitHub
Actions secrets (never as repository files):

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `ANDROID_STORE_PASSWORD`

The workflow's `versionCode` is the monotonically increasing GitHub Actions run
number. The human-readable `versionName` comes from `pubspec.yaml` or the
release tag. Do not reset the run counter for a published application.

The repository does not yet contain a keystore or production signing secret.
