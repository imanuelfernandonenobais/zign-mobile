# Deeplink Handler Documentation

## Overview
This document describes the implementation of deeplink handling in the Zign Flutter application. Deeplinks allow external apps or browsers to open specific screens in the Zign app by using the custom `zign://` URL scheme.

## Deeplink Format

### Mobile Verification Deeplink
```
zign://mobile-verify?user_id=test123
```

**Parameters:**
- `user_id` (required): The unique identifier for the user to verify

## Implementation Details

### 1. Platform Configuration

#### Android (AndroidManifest.xml)
Added intent filter to the MainActivity to handle `zign://` scheme:
```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="zign" />
</intent-filter>
```

#### iOS (Info.plist)
Added URL scheme configuration:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>zign</string>
        </array>
        <key>CFBundleURLName</key>
        <string>Zign App</string>
    </dict>
</array>
```

### 2. Flutter Implementation

#### Dependencies
- **uni_links** (^0.5.1): Package for listening to deeplinks

### 3. Code Structure

#### Main Application (lib/main.dart)
- `MyApp` converted to `StatefulWidget` to handle deeplink streams
- Implements `_initDeepLinkListener()` to listen for incoming deeplinks
- Implements `_handleDeepLink()` to parse and route deeplinks

#### Router Configuration (lib/routes/app_router.dart)
- Added `GoRoute` for `/mobileVerify` path
- Route receives `userId` via `extra` parameter

#### Mobile Verify Screen (lib/features/mobile_verify/mobile_verify_screen.dart)
- Displays mobile verification interface
- Shows user ID that was passed via deeplink
- Includes verify and cancel buttons

## Usage

### Testing Deeplinks

#### Android
Use adb to test deeplinks:
```bash
adb shell am start -W -a android.intent.action.VIEW -d "zign://mobile-verify?user_id=test123" com.example.zign
```

#### iOS
Use xcrun to test deeplinks (simulator):
```bash
xcrun simctl openurl booted "zign://mobile-verify?user_id=test123"
```

Or test on physical device via Safari:
1. Open Safari
2. Type the deeplink URL in the address bar
3. The app will open with the verification screen

### Browser Integration
You can create links in web apps or emails like:
```html
<a href="zign://mobile-verify?user_id=test123">Verify Your Account</a>
```

## Deeplink Handling Flow

1. **User taps deeplink** (from browser, email, or external app)
2. **System opens Zign app** with the deeplink URL
3. **uni_links package** detects the deeplink
4. **_handleDeepLink()** parses the URL and extracts parameters
5. **AppRouter.router.go()** navigates to the appropriate route
6. **Target screen** (MobileVerifyScreen) is displayed with parameters

## Adding New Deeplinks

To add new deeplink routes, follow these steps:

### 1. Add Intent Filter (Android)
Update `android/app/src/main/AndroidManifest.xml` (already configured with `zign://` scheme)

### 2. Update iOS URL Schemes
No additional changes needed if using same scheme

### 3. Create Target Screen
Create a new screen widget in `lib/features/[feature_name]/`

### 4. Add Route
Add a new `GoRoute` in `lib/routes/app_router.dart`:
```dart
GoRoute(
  name: 'newRoute',
  path: '/newRoute',
  builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>?;
    return NewScreen(data: extra);
  }
)
```

### 5. Update Handler
Update the `_handleDeepLink()` method in `lib/main.dart`:
```dart
case 'new-host':
  final data = uri.queryParameters['param'];
  if (data != null && data.isNotEmpty) {
    AppRouter.router.go('/newRoute', extra: {'data': data});
  }
  break;
```

## Error Handling

- Invalid deeplinks are handled gracefully by navigating to home screen (`/`)
- Missing required parameters are handled with default values
- The `_initDeepLinkListener()` includes error handling for listening failures

## Testing Checklist

- [ ] Test app closed state (cold start)
- [ ] Test app in background state (warm start)
- [ ] Test app in foreground state (hot start)
- [ ] Test invalid deeplinks
- [ ] Test missing parameters
- [ ] Test on both Android and iOS
- [ ] Test through browser
- [ ] Test through email client
- [ ] Test via ADB/xcrun commands

## Limitations

- uni_links package is marked as "discontinued" in favor of `app_links`
- Consider migrating to `app_links` package for long-term support
- Dynamic links (Firebase Dynamic Links) are not yet integrated

## Future Improvements

1. Migrate to `app_links` package (successor to uni_links)
2. Add Firebase Dynamic Links support
3. Add deeplink analytics tracking
4. Add more complex deeplink parameter validation
5. Add deeplink error logging

