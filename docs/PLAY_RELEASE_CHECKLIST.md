# Google Play release checklist

- Deploy the API behind HTTPS and ensure profile responses use `Cache-Control:
  no-store`.
- Use per-client/provider-managed profiles; do not distribute administrator
  credentials to every app install.
- Verify the exact Xray/WireGuard native binaries and all distribution licenses.
- Complete the Google Play VPN declaration and accurately describe the
  `VpnService` use in the store listing.
- Add a privacy policy that accurately covers VPN traffic handling, API logs,
  device/network information, and advertising SDK data.
- Configure AdMob consent for regions where required and complete the Play
  Console Data safety form.
- Use production AdMob app/ad-unit IDs. Ads must not impersonate system UI,
  interfere with disconnect, or prevent users from accessing the VPN when the
  ad service fails.
- Check the current target API requirement, foreground-service declarations,
  notification behavior, and VPN disclosure before every submission.
- Test authorized Xray and WireGuard profiles on real Android devices,
  including reconnect, permission denial, network change, DNS, IPv4/IPv6, and
  disconnection.
- Build and sign with the owner's persistent upload key; verify the artifact
  certificate before publishing.

Passing CI is not evidence that a VPN profile works on a real network or that
Google Play will approve the app.
