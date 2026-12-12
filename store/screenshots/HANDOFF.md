# Lumi handoff · 2026-12-12

- Google Play production reported 35 (2.0.0) at 100% rollout. This is the binary rollout. Verify listing assets separately.
- Apple showed iOS 2.0.0 waiting for review. Monthly and yearly subscription updates and the premium group were in a separate pending submission.
- RevenueCat validated both Apple credentials. Monthly, yearly and lifetime products showed Approved in the Apple catalog and Published on Play. A real-device purchase and restore still need verification.
- Only EN and TR artwork is included. Keep EN as the fallback for other languages. Never upload source captures or contact sheets as individual listing images.
- The requested review base fix/glp-audit-dec8 was previously merged into main through PR #77. Review against current main before integration. No merge or new binary release is included in this handoff.

## Listing audit

The public Play web gallery served five Lumi screens ending in Profile for TR. The five images in EN, TR, DE and FR did not match the approved six. Check the phone assets in Play Console, replace the earlier artwork, and verify the live listing after review. Apple still served 1.3.1 in the US and Türkiye. Check the pending version before changing its submission.

The public Play descriptions include dose logging, injection sites, symptoms and nutrition. Turkish short copy omits symptoms. The seven keyword drafts in store_metadata are historical. Check the private App Store Connect field before reuse. Review privacy wording against the photo scan flow.
