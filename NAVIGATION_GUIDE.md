# Navigation Flow Guide

## App Navigation Structure

```
App Start
    ↓
Splash Screen (3 seconds + auth check)
    ↓
├─ User logged in? → Home Page
└─ Not logged in? → Login Page
    ↓ (after successful login)
Home Page
    ↓ (click Posts button)
Posts List Page (Cubit)
    ↓ (click on a post)
Post Detail Page (Cubit)
```

## Features Implemented

### 0. Splash Screen Feature
Auto-login check with branded splash.

**Files Created:**
- [splash_page.dart](lib/features/splash/presentation/pages/splash_page.dart) - Splash screen with 3-second delay

### 1. Authentication Feature
Complete auth feature following Clean Architecture using **Cubit**.

#### Files Created:

**Domain Layer:**
- [user.dart](lib/features/auth/domain/entities/user.dart) - User entity
- [auth_repository.dart](lib/features/auth/domain/repositories/auth_repository.dart) - Auth repository interface
- [login.dart](lib/features/auth/domain/usecases/login.dart) - Login use case
- [logout.dart](lib/features/auth/domain/usecases/logout.dart) - Logout use case
- [get_current_user.dart](lib/features/auth/domain/usecases/get_current_user.dart) - Get current user use case

**Data Layer:**
- [user_model.dart](lib/features/auth/data/models/user_model.dart) - User model
- [auth_local_data_source.dart](lib/features/auth/data/datasources/auth_local_data_source.dart) - Local storage for user
- [auth_repository_impl.dart](lib/features/auth/data/repositories/auth_repository_impl.dart) - Auth repository implementation

**Presentation Layer:**
- [auth_cubit.dart](lib/features/auth/presentation/cubit/auth_cubit.dart) - Auth state manager
- [auth_state.dart](lib/features/auth/presentation/cubit/auth_state.dart) - Auth states
- [login_page.dart](lib/features/auth/presentation/pages/login_page.dart) - Login UI

### 2. Home Page Feature
Dashboard with navigation to other features.

**Files Created:**
- [home_page.dart](lib/features/home/presentation/pages/home_page.dart) - Home dashboard

## How It Works

### Splash Screen Flow

1. **App starts** → Shows Splash Screen for 3 seconds
2. **AuthCubit checks SharedPreferences** via GetCurrentUser UseCase
3. **If user found** → Navigate to Home Page (auto-login!)
4. **If no user** → Navigate to Login Page

### Login Flow

1. **User on Login Page** → Enters email & password
2. **Any email with min 3 char password works** (demo mode)
3. **AuthCubit processes login** → Calls Login UseCase
4. **UseCase calls Repository** → Repository saves user to SharedPreferences
5. **Success** → Navigate to Home Page

### Home Page

- **Welcome message** with user's name
- **Quick action cards**:
  - **Posts** → Navigate to Posts List
  - **Profile** → Coming soon
  - **Settings** → Coming soon
  - **About** → Shows app info
- **User menu** (top right):
  - Shows user avatar and name
  - Logout option

### Logout Flow

1. **User clicks logout** → Shows confirmation dialog
2. **Confirm logout** → AuthCubit calls Logout UseCase
3. **UseCase clears user data** → Removes from local storage
4. **Success** → Navigate back to Login Page

### Navigation to Posts

1. **From Home Page** → Click "Posts" card
2. **Opens Posts List** → Shows all posts (using Cubit)
3. **Click on a post** → Opens Post Detail (using BLoC)
4. **Back button** → Returns to Home Page

## Code Highlights

### Login Page Features

```dart
// Simple validation
- Email must contain @
- Password must be at least 3 characters

// Visual features
- Gradient background
- Card-based form
- Password visibility toggle
- Loading state during login
- Error messages via SnackBar
```

### Home Page Features

```dart
// User info display
- Shows logged-in user name and email
- User avatar with first letter of name

// Navigation cards
- Grid layout with 4 cards
- Icons with background colors
- Tap to navigate or show message

// Logout
- Confirmation dialog
- Proper cleanup of user data
```

### State Management

**AuthCubit manages:**
- `AuthInitial` - Initial state
- `AuthLoading` - During login/logout
- `AuthAuthenticated` - User logged in (contains User object)
- `AuthUnauthenticated` - User logged out
- `AuthError` - Login/logout error

## User Experience Flow

### First Time User

1. Open app → Login screen
2. Enter `user@example.com` and `password`
3. Click Login → Navigate to Home
4. See welcome message with username
5. Click Posts → See posts list
6. Click a post → See post details
7. Navigate back to Home
8. Logout → Back to Login

### Returning User

If user was logged in before:
1. Open app → Login screen (user needs to login again each time)
2. Login with any credentials
3. Continue using the app

**Note:** Currently, the app doesn't auto-login on restart. This is intentional for demo purposes. To add auto-login, modify [main.dart](lib/main.dart) to check auth status on startup.

## Testing the Flow

### Test Login

Try these:
- ✅ Valid: `test@example.com` + `12345`
- ✅ Valid: `any@email.com` + `password`
- ❌ Invalid: Empty email
- ❌ Invalid: Email without @
- ❌ Invalid: Password less than 3 chars

### Test Navigation

1. Login → Should go to Home
2. Click Posts → Should open Posts list
3. Click a post → Should open Post detail
4. Back button → Should return to Posts list
5. Back button → Should return to Home

### Test Logout

1. From Home, click user avatar
2. Click Logout
3. Confirm in dialog
4. Should return to Login page

## State Persistence

**Currently persisted:**
- User data in SharedPreferences (during session)

**Not persisted:**
- Auto-login status (need to login each time app opens)

**To add auto-login:**

1. Save a "isLoggedIn" flag in SharedPreferences
2. Check on app start in main.dart
3. Navigate to Home if logged in, else Login

Example:
```dart
// In main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();

  // Check if user is logged in
  final authCubit = di.getIt<AuthCubit>();
  await authCubit.checkAuthStatus();

  runApp(const MainApp());
}

// Then in MainApp, use BlocBuilder to decide initial route
```

## Routing Summary

| From | To | Trigger | State Manager |
|------|------|---------|---------------|
| Splash | Home | User logged in | AuthCubit |
| Splash | Login | No user found | AuthCubit |
| Login | Home | Successful login | AuthCubit |
| Home | Posts List | Click Posts card | PostsCubit |
| Posts List | Post Detail | Click on a post | PostDetailCubit |
| Post Detail | Posts List | Back button | - |
| Posts List | Home | Back button | - |
| Home | Login | Logout | AuthCubit |

## Dependencies Used

All features use the same dependencies from [pubspec.yaml](pubspec.yaml):
- `flutter_bloc` - State management
- `get_it` - Dependency injection
- `shared_preferences` - Local storage
- `equatable` - Value equality
- `dartz` - Functional programming

## File Count

**Auth Feature:**
- Domain: 5 files
- Data: 3 files
- Presentation: 3 files
- **Total: 11 files**

**Home Feature:**
- Presentation: 1 file
- **Total: 1 file**

**Grand Total: 12 new files** (plus updates to DI and main.dart)

## Clean Architecture in Action

All features follow the same pattern:

1. **User interacts with UI** (Presentation Layer)
2. **Cubit/BLoC processes** (Presentation Layer)
3. **Calls UseCase** (Domain Layer)
4. **UseCase calls Repository** (Domain Layer)
5. **Repository calls DataSource** (Data Layer)
6. **DataSource does actual work** (Data Layer)
7. **Result flows back up the chain**
8. **UI updates based on new state**

This maintains separation of concerns and makes the code:
- ✅ Testable
- ✅ Maintainable
- ✅ Scalable
- ✅ Easy to understand

## Next Steps

You can now:
1. Run the app and test the complete flow
2. Add more features following the same pattern
3. Implement real API for authentication
4. Add persistent login (auto-login)
5. Add more pages (Profile, Settings, etc.)

Enjoy your Clean Architecture Flutter app with complete navigation! 🚀
