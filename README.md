# Dynamic UPI QR Code  ·  v6.2

Premium UPI payment QR codes in seconds - for shops, freelancers, and credit card bill collection.
Create a QR with a pre-filled amount and note that works with every UPI app, share it as a polished card, manage saved QRs in the Library, and let payers open their UPI app in one tap.

**Web app:** https://therjmali.github.io/dynamic-upi-qr-code/  
**Android app:** [Download the latest APK](downloads/Dynamic-UPI-QR-Code-latest.apk) - works online and offline

## Highlights
- **Floating Bottom Pill Navigation**: switch seamlessly between **UPI**, **Credit Card**, and **Library**
- **Full QR Library**: save UPI & Credit Card QRs on-device, search & filter, pin favorites, categorize with tags, open in Editor, directly share JPG + `upi://pay` link, download JPG / SVG directly, preview fullscreen with quick amount override, duplicate, and export/import JSON backups
- **UPI QR** and **Credit Card QR** (Axis, ICICI, SBI Card, IDFC FIRST, AU, American Express) with separate themes
- The BHIM mark sits in the centre of every QR (scan-tested), including exports
- **BitChord-Inspired Liquid Glass UI**: crisp `#FFFFFF`/`#F7F7F9` light mode & true OLED `#000000`/`#0D0D0F` dark mode with `#FA2D48` accent, specular `45°` glass rim highlights, wide Apple-green switches, and lifted-pill dock physics
- **Dynamic Live Status Pill**: real-time status & 1-tap fullscreen QR presentation (`⛶ Present`) from both Editor and Library
- **Five Premium Card Designs**: Emerald Aurora, BitChord Obsidian, Crystal Glass, Midnight Gold, and Bharat Tricolor — swipe the card to switch
- Upload or paste an existing QR and every detail is filled in automatically
- Download as JPG or SVG, share the card with the real `upi://pay?...` link, or copy a web pay link
- Payer page that opens Google Pay, PhonePe, Paytm or any UPI app directly
- Quick amount chips, UPI handle recognition, clear / undo
- Private by design: everything runs on your device - no account, no tracking, nothing uploaded

## Deploy (GitHub Pages)
Settings -> Pages -> Deploy from a branch -> `main` / `(root)` -> Save.

## Android app
Install on Android 10 or newer (allow "install unknown apps" for your browser when asked).

- **Bottom Pill Navigation:** one-tap switching between **UPI**, **Credit Card**, and **Library** with native back-button support and dynamic status/navigation bar theming.
- **Share a QR from Gallery:** open any QR image in Gallery / Photos -> Share -> **Dynamic UPI QR / Read UPI QR**. The app reads it and fills in the name, UPI ID, amount and note.
- **Online or offline:** everything is bundled in the app, so it works without internet. When online it also checks for updates.
- **Updates:** when a new version is released, an "Update available" banner appears inside the app. Tap **Update** to download, verify and install it (footer -> *Check for updates* for a manual check).
- Saves the JPG to Gallery, JSON backups & SVGs to Downloads, shares to WhatsApp, uploads or pastes a QR, and opens GPay / PhonePe / Paytm directly.

### Releasing a new version
1. Change the app (web files and/or `android/`).
2. From `android/` run `VNAME=<new name> VCODE=<higher build number> NOTES="note one|note two" KS=<keystore> KSPASS=<password> ./build-apk.sh`
   - this signs the APK with the same key and rewrites `downloads/latest.json`.
3. Commit and push. Installed apps read `downloads/latest.json` and offer the upgrade.

(c) 2026 Rana. All rights reserved.
