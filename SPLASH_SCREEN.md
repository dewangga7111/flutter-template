# Splash Screen with Auto-Login

## Overview

The splash screen checks if a user is already logged in (via SharedPreferences) and automatically navigates to the appropriate page:
- **If logged in** → Navigate to Home Page
- **If not logged in** → Navigate to Login Page

## How It Works

### App Flow with Splash Screen

```
App Start
    ↓
Splash Screen
    ↓
Check SharedPreferences
    ├─ User exists? → Home Page
    └─ No user? → Login Page
```

### Implementation

**File Created:**
- [splash_page.dart](lib/features/splash/presentation/pages/splash_page.dart)

**File Updated:**
- [main.dart](lib/main.dart) - Changed initial route to SplashPage

### Code Flow

1. **App starts** → Shows Splash Screen
2. **SplashPage creates AuthCubit** → Calls `checkAuthStatus()`
3. **AuthCubit checks SharedPreferences** via GetCurrentUser UseCase
4. **Repository reads cached user**:
   - If user exists → Emit `AuthAuthenticated` state
   - If no user → Emit `AuthUnauthenticated` state
5. **BlocListener responds** to state changes:
   - `AuthAuthenticated` → Navigate to HomePage
   - `AuthUnauthenticated` → Navigate to LoginPage
   - `AuthError` → Navigate to LoginPage

## Features

### Splash Screen UI
- **Gradient background** (Blue to Purple)
- **App logo** (Flutter Dash icon)
- **App name** ("Clean Architecture Demo App")
- **Loading indicator** with animation
- **Auto-navigation** based on auth status

### Auto-Login Logic

The `checkAuthStatus()` method in AuthCubit:

```dart
Future<void> checkAuthStatus() async {
  emit(AuthLoading());

  final result = await getCurrentUserUseCase(NoParams());

  result.fold(
    (failure) => emit(AuthUnauthenticated()),
    (user) {
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthUnauthenticated());
      }
    },
  );
}
```

### Data Persistence

**Stored in SharedPreferences:**
```dart
Key: 'CACHED_USER'
Value: JSON string of UserModel
{
  "id": "1",
  "name": "USER",
  "email": "user@example.com"
}
```

**When user logs in:**
- User data is saved to SharedPreferences

**When user logs out:**
- User data is removed from SharedPreferences

**On app restart:**
- Splash screen checks if user data exists
- Auto-login if found

## User Experience

### First Time User (Fresh Install)

1. Open app → Splash screen appears
2. Check SharedPreferences → No user found
3. Navigate to Login page (2-3 seconds)
4. User logs in → Data saved
5. Navigate to Home page

### Returning User (Previously Logged In)

1. Open app → Splash screen appears
2. Check SharedPreferences → User found
3. Navigate directly to Home page (2-3 seconds)
4. User sees their personalized dashboard

### After Logout

1. User clicks logout → Data cleared from SharedPreferences
2. Navigate to Login page
3. Next app restart → No user found → Login page

## Testing the Flow

### Test Fresh Install
1. Clear app data or use fresh install
2. Open app
3. Should see: Splash → Login page

### Test Auto-Login
1. Login with any credentials
2. Close app completely
3. Reopen app
4. Should see: Splash → Home page (auto-login!)

### Test After Logout
1. From Home page, logout
2. Close app
3. Reopen app
4. Should see: Splash → Login page

## State Management

The splash screen uses the same `AuthCubit` with these states:

```dart
AuthLoading        // Checking SharedPreferences
AuthAuthenticated  // User found → Go to Home
AuthUnauthenticated // No user → Go to Login
AuthError          // Error → Go to Login
```

## Architecture

The splash screen follows Clean Architecture:

```
Splash Screen (Presentation)
    ↓
AuthCubit (Presentation)
    ↓
GetCurrentUser UseCase (Domain)
    ↓
AuthRepository (Domain Interface)
    ↓
AuthRepositoryImpl (Data)
    ↓
AuthLocalDataSource (Data)
    ↓
SharedPreferences (External)
```

## Navigation Flow

```
main.dart
    ↓
SplashPage
    ├─ [User exists]
    │   ↓
    │   HomePage
    │   ↓
    │   Posts, Profile, etc.
    │
    └─ [No user]
        ↓
        LoginPage
        ↓
        [After login]
        ↓
        HomePage
```

## Customization

### Change Splash Duration

The navigation happens automatically when auth check completes. To add a minimum display time:

```dart
Future<void> checkAuthStatus() async {
  emit(AuthLoading());

  // Add minimum delay
  await Future.delayed(const Duration(seconds: 2));

  final result = await getCurrentUserUseCase(NoParams());
  // ... rest of code
}
```

### Customize Splash UI

Edit [splash_page.dart](lib/features/splash/presentation/pages/splash_page.dart):

```dart
// Change colors
colors: [
  Colors.green.shade600,
  Colors.teal.shade800,
],

// Change icon
icon: Icons.account_circle,

// Change app name
'Your App Name'
```

### Add App Version

```dart
const Text(
  'v1.0.0',
  style: TextStyle(
    fontSize: 12,
    color: Colors.white54,
  ),
),
```

## Benefits

✅ **Better UX** - No need to login every time
✅ **Professional** - Standard app behavior
✅ **Smooth transition** - Loading state while checking
✅ **Clean Architecture** - Follows same pattern
✅ **Reuses existing code** - Uses AuthCubit and UseCases
✅ **Secure** - Data stored locally, not exposed

## Security Considerations

**Current Implementation:**
- User data stored in SharedPreferences (plain JSON)
- Suitable for demo/development

**For Production:**
Consider adding:
- Encrypted storage (flutter_secure_storage)
- Token expiration
- Refresh tokens
- Biometric authentication
- SSL certificate pinning

## Files Summary

**New Files: 1**
- Splash Page UI and logic

**Modified Files: 1**
- main.dart (changed initial route)

**Reused Components:**
- AuthCubit
- GetCurrentUser UseCase
- AuthRepository
- AuthLocalDataSource

## Complete Flow Diagram

```
┌─────────────┐
│   App Start │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Splash    │ (Shows loading)
└──────┬──────┘
       │
       ▼
┌─────────────────────┐
│ Check SharedPrefs   │
└──────┬──────────────┘
       │
       ├─────────────┐
       │             │
       ▼             ▼
┌─────────┐   ┌───────────┐
│ User    │   │  No User  │
│ Found   │   │  Found    │
└────┬────┘   └─────┬─────┘
     │              │
     ▼              ▼
┌─────────┐   ┌───────────┐
│  Home   │   │   Login   │
│  Page   │   │   Page    │
└────┬────┘   └─────┬─────┘
     │              │
     │              ▼
     │         ┌───────────┐
     │         │  Login    │
     │         │  Success  │
     │         └─────┬─────┘
     │              │
     └──────────────┘
           │
           ▼
     ┌───────────┐
     │  Continue │
     │  Using    │
     │  App      │
     └───────────┘
```

Your app now has a professional splash screen with auto-login functionality! 🎉
