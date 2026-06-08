# Deeplink Testing Guide for Zign App

## Quick Start

The Zign app now supports deeplinks with the `zign://` scheme. Users can open the mobile verification screen directly from external apps, emails, browsers, or SMS.

## Deeplink Format

```
zign://mobile-verify?user_id=test123
```

## Testing Methods

### Method 1: Android Device/Emulator (Using ADB)

#### Prerequisites
- Android SDK tools installed
- Device connected or emulator running
- App package name: `com.example.zign` (adjust if different)

#### Test Commands

**Cold Start (App closed):**
```bash
adb shell am start -W -a android.intent.action.VIEW -d "zign://mobile-verify?user_id=test123" com.example.zign
```

**Warm Start (App in background):**
```bash
# First, launch the app normally
adb shell am start -n com.example.zign/.MainActivity

# Then send the deeplink (simulate notification tap)
adb shell am start -W -a android.intent.action.VIEW -d "zign://mobile-verify?user_id=test123" com.example.zign
```

### Method 2: iOS Device/Simulator (Using xcrun)

#### Prerequisites
- Xcode installed
- iPhone simulator running or device connected

#### Test Commands

**Using xcrun (Simulator only):**
```bash
# Find simulator UDID
xcrun simctl list devices

# Open deeplink
xcrun simctl openurl booted "zign://mobile-verify?user_id=test123"
```

**Using URL Scheme (Device):**
```bash
# Open Safari and type directly:
zign://mobile-verify?user_id=test123
```

### Method 3: Browser (Any Platform)

#### Create an HTML Link
```html
<!DOCTYPE html>
<html>
<head>
    <title>Zign Deeplink Test</title>
</head>
<body>
    <h1>Zign Mobile Verification</h1>
    <a href="zign://mobile-verify?user_id=test123">
        Click here to verify your account
    </a>
</body>
</html>
```

#### Using DevTools Console
```javascript
// Safari/Chrome console
window.location.href = "zign://mobile-verify?user_id=test123";
```

### Method 4: Email Client

Send an email with the following HTML content:
```html
<a href="zign://mobile-verify?user_id=test123">
    Verify Your Account
</a>
```

### Method 5: SMS (via URL Shortener)

1. Create a shortened URL pointing to your deeplink
2. Send SMS to test device
3. Tap the link in the message

## Expected Behavior

When the deeplink is activated:

1. ✅ App opens (or comes to foreground)
2. ✅ User is taken to the Mobile Verification screen
3. ✅ Screen displays the `user_id` from the deeplink
4. ✅ User can see "test123" in the User ID field
5. ✅ User can tap "Verify" or "Cancel" buttons

## Test Cases

### Positive Cases ✅

| Test Case | Deeplink | Expected Result |
|-----------|----------|-----------------|
| Basic mobile verify | `zign://mobile-verify?user_id=test123` | Mobile verify screen shown with user_id="test123" |
| Different user ID | `zign://mobile-verify?user_id=user456` | Mobile verify screen shown with user_id="user456" |
| Alphanumeric ID | `zign://mobile-verify?user_id=abc123XYZ` | Mobile verify screen shown with correct ID |
| URL encoded space | `zign://mobile-verify?user_id=test%20user` | Mobile verify screen shown with user_id="test user" |
| Cold start | App not running, then deeplink | App opens directly to mobile verify screen |
| Warm start | App in background, then deeplink | App comes to foreground on mobile verify screen |

### Negative Cases ⚠️

| Test Case | Deeplink | Expected Result |
|-----------|----------|-----------------|
| Missing user_id | `zign://mobile-verify` | Mobile verify screen shown with user_id="unknown" |
| Empty user_id | `zign://mobile-verify?user_id=` | Mobile verify screen shown with user_id="unknown" |
| Unknown host | `zign://unknown-path` | App navigates to home screen |
| No scheme | `mobile-verify?user_id=test123` | No action (invalid deeplink) |
| Malformed URL | `zign://mobile-verify?user_id` | Handled gracefully |

## Debugging

### Android Logcat
```bash
# View all logs
adb logcat

# Filter for zign app
adb logcat | grep zign

# Clear logcat and capture new logs
adb logcat -c
adb logcat *:S zign:V
```

### iOS Console
1. Connect device to Mac
2. Open Xcode
3. Window → Devices and Simulators
4. Select device → View device logs

### Flutter Debug Output
The app logs deeplink handling in debug mode:
- Check Flutter console for deeplink parsing info
- Check for any errors in state management

## Troubleshooting

### App doesn't respond to deeplink

1. **Verify package name:**
   ```bash
   adb shell cmd package list packages | grep zign
   ```

2. **Check AndroidManifest.xml:**
   - Ensure intent-filter is present
   - Check that `android:exported="true"` on MainActivity

3. **Check Info.plist (iOS):**
   - Verify `CFBundleURLSchemes` contains "zign"
   - Check `CFBundleURLName` is set

4. **Reinstall app:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

### Wrong screen appears

1. Verify app_router.dart has `/mobileVerify` route
2. Check deeplink handler in main.dart
3. Ensure URL scheme matches exactly (case-sensitive)

### User ID not showing

1. Check query parameters in URL: `?user_id=VALUE`
2. Verify URL encoding if using special characters
3. Check MobileVerifyScreen receives parameter correctly

## Production Considerations

### Before Release

- [ ] Test deeplinks on physical devices
- [ ] Test on multiple Android versions
- [ ] Test on multiple iOS versions
- [ ] Test network conditions (offline, slow)
- [ ] Test app state transitions
- [ ] Document deeplink URLs for stakeholders
- [ ] Set up deeplink analytics
- [ ] Test error scenarios

### Security

- ✅ Validate all deeplink parameters
- ✅ Check user authentication before sensitive operations
- ✅ Use HTTPS for app-to-web communication
- ✅ Implement rate limiting if needed
- ✅ Log deeplink events for security audit

## Additional Resources

- [Android Deep Links Documentation](https://developer.android.com/training/app-links)
- [iOS URL Schemes Documentation](https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app)
- [Go Router Documentation](https://pub.dev/packages/go_router)
- [uni_links Documentation](https://pub.dev/packages/uni_links)

## Support

For issues or questions about deeplink implementation:
1. Check DEEPLINK_IMPLEMENTATION.md for technical details
2. Review test cases above
3. Check Flutter console for error messages
4. Review platform-specific logs (logcat for Android, Console for iOS)

