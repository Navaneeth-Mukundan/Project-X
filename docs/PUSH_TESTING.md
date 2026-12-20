# Testing push notifications and deep links

Every push opens a screen through a **link** in the message `data`:

| link | opens |
|---|---|
| `projectx://company/INFY` | the INFY company screen, on top of whatever tab is open |
| `projectx://alerts` | the Alerts tab |

Anything else is ignored. The link goes in the `link` data key. Two optional keys:
`channel` = `alerts` (high importance) or `updates` (default, used when missing).

## 1. Get the phone's FCM token
1. Run a **debug** build on the emulator (Google Play image) or a phone: `flutter run`.
2. Star any stock. This is when the app asks for notification permission (never on launch). Tap Allow.
3. In the run log look for the line `FCM token: <long string>`. Copy it.
   (The token is only sent to our backend for accounts with a verified email. The console test does not need that.)

## 2. Send from the Firebase console
1. Firebase console → your project → **Engage → Messaging → Create your first campaign → Firebase Notification messages**.
2. Enter a title and text, then click **Send test message**, paste the token, **Test**.
3. For the deep link, use the full campaign instead (a test send may not carry custom data): in step **Additional options** (the last step before Review) set
   - **Custom data**: key `link`, value `projectx://company/INFY`
   - **Android Notification Channel**: `alerts`
   and target the app (or a user segment containing your device).

## 3. Check all three states
| state | how | expect |
|---|---|---|
| killed | swipe the app away from recents, send the push, tap the notification | app starts, lands on Home, then the INFY screen opens on top |
| background | press Home, send, tap | INFY screen opens on top of the tab you were on |
| foreground | keep the app open, send | Android draws nothing for FCM in the foreground, so the app draws its own notification on the chosen channel; tap it, same result |

## Without Firebase: test the link itself
```
adb shell am start -a android.intent.action.VIEW -d "projectx://company/INFY" com.grammers.projectx
adb shell am start -a android.intent.action.VIEW -d "projectx://alerts" com.grammers.projectx
```

## Android channels
Two channels exist after first start: **Alerts** (high) and **Updates** (normal). Long-press the notification, or
Settings → Apps → Project X → Notifications to see them. Pushes that Android draws while the app is closed use the
channel named in the message, or `updates` when none is named.
