# 9090 VPN

Private Flutter Android client with an admin-managed server catalogue and a
Docker-deployable API.

## What is included

- Flutter client that loads server metadata from the API and fetches a profile
  only when the user connects.
- Xray engine through the account-owned `flutter_v2ray_client` fork and
  WireGuard through the `flutter_wireguard_tunnel` adapter used by the existing
  account project.
- Persian admin page at `/admin` for adding, editing, enabling, and removing
  server profiles.
- PostgreSQL storage with AES-256-GCM encryption for profiles at rest.
- AdMob banner and interstitial placements. Test ad units are used in debug;
  release ads require the app's own AdMob identifiers and consent setup.
- Owner-provided brand artwork at `assets/images/9090-vpn-logo.png`, also used
  for the Android launcher icon.

The app does not generate VPN servers or credentials. An administrator must
provide working, authorized Xray share links/JSON or standard WireGuard
`wg-quick` profiles. Supported Xray links include VLESS, VMess, Trojan,
Shadowsocks, SOCKS, Hysteria, and Hysteria2, subject to the pinned Xray
engine's actual capabilities. A protocol name in the admin form does not prove
that a particular server profile works.

## Local API and admin panel

1. Copy `.env.example` to `.env`. Replace all sample values with unique
   credentials; do not commit `.env`.
2. Generate secrets with:

   ```sh
   openssl rand -hex 32
   openssl rand -base64 32
   ```

   Use a 32-byte base64 value for `CONFIG_ENCRYPTION_KEY`; use long random
   values for `ADMIN_PASSWORD`, `SESSION_SECRET`, and `POSTGRES_PASSWORD`.
   Keep the database URL password in sync with `POSTGRES_PASSWORD`.
3. Start the API and database:

   ```sh
   docker compose up --build
   ```
4. Open `http://localhost:8080/admin` for local testing and sign in with the
   admin credentials from `.env`.

The API is HTTP-only in this local setup. Before exposing it to users, deploy
behind HTTPS, keep the database and app port private behind a reverse proxy,
configure backups for both PostgreSQL and the encryption key, and set
`API_BASE_URL` to the HTTPS origin when building the app. Losing the encryption
key makes stored profiles unrecoverable.

The public profile endpoint intentionally delivers a connection profile to the
client. A determined user can extract a profile after receiving it; at-rest
encryption does not prevent that. Use dedicated client profiles or provider-side
provisioning for production rather than sharing administrator or infrastructure
credentials.

## Flutter client

Requires Flutter stable, Android SDK, and Java 17. Generate the Android
scaffolding once from the repository root, then install dependencies and run:

```sh
flutter create --platforms=android --org com.nova9090 .
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

For a physical Android test device, replace `10.0.2.2` with the development
computer's LAN address and enable cleartext only in a local debug build. Never
use an HTTP API origin in a release build.

The WireGuard profile is kept in memory and fetched just before connection.
Android's VPN permission prompt is handled by the engine. Xray profiles are
parsed by the pinned engine or supplied as full JSON. A successful engine
startup is not by itself proof of DNS, IPv6, UDP, or general data-plane health;
verify real server traffic on a device before launch.

## Ads

The home screen shows a banner when available. A preloaded interstitial may
appear after the user taps Connect and another may appear after the connection
engine starts successfully. If an ad cannot be loaded or displayed, the VPN
operation continues. AdMob chooses the creative and its duration, so the app
cannot promise an exact five-second ad. No ad is shown when disconnecting.

Configure the real AdMob app ID and the
`ADMOB_BANNER_AD_UNIT_ID`/`ADMOB_INTERSTITIAL_AD_UNIT_ID` production variables
for the release workflow. Do not use Google's test IDs for production.
Configure a consent message in
AdMob and complete the privacy policy and Play Console Data safety declarations
before release.

## Signing and versioning

The Android release signing key must be generated and retained by the owner.
Never commit a keystore, passwords, VPN profile, or signing properties. Keep
one signing key for all updates; changing it normally prevents existing users
from updating the installed app. Set the keystore and passwords only in the
release CI secret store when the owner is ready. The Android workflow uses its
run number as `versionCode` for each build.

## Release status

This repository is an implementation in progress, not a Play Store-ready or
Play-approved product. Before a public release, configure the real HTTPS host,
production AdMob IDs and user-consent flow, the owner-controlled signing key,
privacy/support pages, target API level, and approved VPN server profiles.
Review the Xray native binary's redistribution/license provenance as well as
Google Play's current VPN, user-data, and advertising policies. Test connection
and disconnection with owner-authorized servers on supported Android devices.
