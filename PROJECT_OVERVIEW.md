# Project Overview - Clean Architecture Template

## What You Have Now

A complete **Flutter Clean Architecture** template with:
- ✅ Three-layer architecture (Domain, Data, Presentation)
- ✅ BLoC and Cubit examples
- ✅ Dependency injection with GetIt
- ✅ Offline capability with caching
- ✅ Network connectivity checking
- ✅ Error handling with Either pattern
- ✅ Working example feature (Posts)

## Complete File Structure

```
template_mobile/
│
├── lib/
│   ├── core/                                    # Shared across features
│   │   ├── constants/
│   │   │   └── api_constants.dart              # API config (base URL, timeouts)
│   │   ├── di/
│   │   │   └── injection_container.dart        # Dependency injection setup
│   │   ├── error/
│   │   │   ├── exceptions.dart                 # ServerException, CacheException
│   │   │   └── failures.dart                   # ServerFailure, CacheFailure
│   │   ├── network/
│   │   │   └── network_info.dart               # Check internet connectivity
│   │   └── usecases/
│   │       └── usecase.dart                    # Base UseCase class
│   │
│   ├── features/                                # Feature-based modules
│   │   └── posts/                              # Example: Posts feature
│   │       │
│   │       ├── data/                           # DATA LAYER
│   │       │   ├── datasources/
│   │       │   │   ├── post_remote_data_source.dart    # API calls (Dio)
│   │       │   │   └── post_local_data_source.dart     # Cache (SharedPreferences)
│   │       │   ├── models/
│   │       │   │   └── post_model.dart                 # JSON ↔ Model ↔ Entity
│   │       │   └── repositories/
│   │       │       └── post_repository_impl.dart       # Implements domain interface
│   │       │
│   │       ├── domain/                         # DOMAIN LAYER (Pure Business Logic)
│   │       │   ├── entities/
│   │       │   │   └── post.dart                       # Business object
│   │       │   ├── repositories/
│   │       │   │   └── post_repository.dart            # Abstract contract
│   │       │   └── usecases/
│   │       │       ├── get_posts.dart                  # Get all posts
│   │       │       └── get_post.dart                   # Get single post
│   │       │
│   │       └── presentation/                   # PRESENTATION LAYER
│   │           ├── bloc/                               # BLoC example
│   │           │   ├── post_detail_bloc.dart          # Event-driven
│   │           │   ├── post_detail_event.dart         # LoadPostDetail event
│   │           │   └── post_detail_state.dart         # States for detail
│   │           ├── cubit/                              # Cubit example
│   │           │   ├── posts_cubit.dart               # Method-driven
│   │           │   └── posts_state.dart               # States for list
│   │           ├── pages/
│   │           │   ├── posts_page.dart                # List page (uses Cubit)
│   │           │   └── post_detail_page.dart          # Detail page (uses BLoC)
│   │           └── widgets/
│   │               └── post_card.dart                 # Reusable card widget
│   │
│   └── main.dart                                # App entry point + DI initialization
│
├── ARCHITECTURE.md                              # Detailed architecture explanation
├── QUICK_REFERENCE.md                           # Quick reference guide
└── pubspec.yaml                                 # Dependencies
```

## The Three Layers Explained

### 🎯 Domain Layer (Business Logic Core)
**Purpose**: Pure business logic, no external dependencies

**Files Created**:
- [post.dart](lib/features/posts/domain/entities/post.dart) - Business entity
- [post_repository.dart](lib/features/posts/domain/repositories/post_repository.dart) - Repository contract
- [get_posts.dart](lib/features/posts/domain/usecases/get_posts.dart) - Fetch all posts use case
- [get_post.dart](lib/features/posts/domain/usecases/get_post.dart) - Fetch single post use case

**Key Characteristics**:
- ❌ No Flutter imports
- ❌ No package dependencies (except Equatable/Dartz)
- ✅ Pure Dart code
- ✅ Can be reused across platforms

### 📦 Data Layer (Data Management)
**Purpose**: Handle all data operations (API, Cache, Database)

**Files Created**:
- [post_model.dart](lib/features/posts/data/models/post_model.dart) - Model with JSON serialization
- [post_remote_data_source.dart](lib/features/posts/data/datasources/post_remote_data_source.dart) - API calls
- [post_local_data_source.dart](lib/features/posts/data/datasources/post_local_data_source.dart) - Local cache
- [post_repository_impl.dart](lib/features/posts/data/repositories/post_repository_impl.dart) - Repository implementation

**Key Responsibilities**:
- 🌐 Fetch data from API (using Dio)
- 💾 Cache data locally (using SharedPreferences)
- 🔄 Convert Model ↔ Entity
- ⚠️ Handle exceptions → return Failures

### 🎨 Presentation Layer (UI)
**Purpose**: Display data and handle user interactions

**Files Created**:
#### Cubit Example (Simpler):
- [posts_cubit.dart](lib/features/posts/presentation/cubit/posts_cubit.dart) - State manager
- [posts_state.dart](lib/features/posts/presentation/cubit/posts_state.dart) - States
- [posts_page.dart](lib/features/posts/presentation/pages/posts_page.dart) - List UI

#### BLoC Example (Event-driven):
- [post_detail_bloc.dart](lib/features/posts/presentation/bloc/post_detail_bloc.dart) - State manager
- [post_detail_event.dart](lib/features/posts/presentation/bloc/post_detail_event.dart) - Events
- [post_detail_state.dart](lib/features/posts/presentation/bloc/post_detail_state.dart) - States
- [post_detail_page.dart](lib/features/posts/presentation/pages/post_detail_page.dart) - Detail UI

#### Shared:
- [post_card.dart](lib/features/posts/presentation/widgets/post_card.dart) - Reusable widget

## Data Flow Example

Let's trace what happens when user opens the app:

```
1. User opens app
   ↓
2. main.dart initializes DI
   ├─ Registers all dependencies
   └─ Opens PostsPage

3. PostsPage creates PostsCubit
   ↓
4. PostsCubit.loadPosts() called
   ↓
5. Cubit emits PostsLoading state
   ├─ UI shows loading spinner
   ↓
6. Cubit calls GetPosts UseCase
   ↓
7. UseCase calls PostRepository.getPosts()
   ↓
8. Repository checks network connectivity
   ├─ If ONLINE:
   │   ├─ Calls PostRemoteDataSource
   │   ├─ Fetches from API (https://jsonplaceholder.typicode.com/posts)
   │   ├─ Caches to PostLocalDataSource
   │   └─ Returns List<Post>
   └─ If OFFLINE:
       ├─ Calls PostLocalDataSource
       ├─ Reads from cache
       └─ Returns cached List<Post>
   ↓
9. UseCase returns Either<Failure, List<Post>>
   ↓
10. Cubit handles result:
    ├─ Success → emits PostsLoaded(posts)
    └─ Failure → emits PostsError(message)
    ↓
11. UI rebuilds with new state
    ├─ PostsLoaded → Shows list of posts
    └─ PostsError → Shows error message

12. User taps a post card
    ↓
13. Navigates to PostDetailPage
    ↓
14. PostDetailBloc receives LoadPostDetail event
    (Similar flow as above, but for single post)
```

## Key Differences: BLoC vs Cubit

### In This Project:

#### Posts List → Uses Cubit
**Why?** Simple operations (load, refresh)

```dart
// Usage in UI
context.read<PostsCubit>().loadPosts();
context.read<PostsCubit>().refresh();
```

#### Post Detail → Uses BLoC
**Why?** Demonstrates event tracking

```dart
// Usage in UI
context.read<PostDetailBloc>().add(LoadPostDetail(postId: 1));
```

## Dependencies Explained

| Package | What It Does | Where Used |
|---------|-------------|------------|
| **flutter_bloc** | State management | Cubit & BLoC |
| **get_it** | Dependency injection | injection_container.dart |
| **dio** | HTTP client | Remote data sources |
| **dartz** | Either<L,R> type | Error handling |
| **equatable** | Value comparison | Entities, States, Events |
| **shared_preferences** | Local storage | Cache data sources |
| **internet_connection_checker_plus** | Network status | NetworkInfo |

## What Works Now

### ✅ Features Implemented:

1. **Posts List Screen**
   - Fetches posts from API
   - Shows loading state
   - Displays posts in cards
   - Pull-to-refresh
   - Error handling with retry
   - Offline mode (uses cache)

2. **Post Detail Screen**
   - Fetches single post by ID
   - Shows loading state
   - Displays full post details
   - Error handling with retry

3. **Offline Support**
   - Automatically caches API responses
   - Falls back to cache when offline
   - Shows appropriate errors

4. **State Management**
   - Cubit example (Posts List)
   - BLoC example (Post Detail)
   - Both fully functional

## Running the App

### Option 1: Chrome (Web)
```bash
flutter run -d chrome
```

### Option 2: Android Emulator
```bash
flutter run
```

### Option 3: Physical Device
```bash
# Connect device via USB
flutter devices
flutter run -d <device-id>
```

## Testing the App

### Test Offline Mode:
1. Run app and load posts
2. Turn off internet
3. Pull to refresh
4. Should show cached posts

### Test Error Handling:
1. Turn off internet
2. Clear app data (to clear cache)
3. Open app
4. Should show error with retry button

### Test BLoC vs Cubit:
1. Posts List page uses Cubit
2. Tap a post to see Detail page (uses BLoC)
3. Both achieve same result with different patterns

## Next Steps to Customize

### 1. Change API
Edit [api_constants.dart](lib/core/constants/api_constants.dart):
```dart
static const String baseUrl = 'https://your-api.com';
```

### 2. Add Authentication
Create new feature:
```
features/
└── auth/
    ├── domain/
    ├── data/
    └── presentation/
```

### 3. Add New Feature
Follow the pattern:
1. Create domain layer (entities, repositories, usecases)
2. Create data layer (models, datasources, repository impl)
3. Create presentation layer (cubit/bloc, pages, widgets)
4. Register in [injection_container.dart](lib/core/di/injection_container.dart)

### 4. Switch to Database
Replace SharedPreferences with:
- **Hive**: Fast key-value database
- **Floor**: SQLite wrapper (Room equivalent)
- **Drift**: Reactive persistence library

## Documentation Files

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Complete architecture explanation with examples
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick patterns and commands reference
- **[PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md)** - This file (overview)

## Folder Size Reference

```
Domain Layer     → ~4 files  (Lightweight, pure logic)
Data Layer       → ~4 files  (Models, datasources, repo impl)
Presentation     → ~6 files  (States, events, cubit/bloc, pages, widgets)
Total per feature: ~14 files
```

## Common Operations

### Add a new state to Cubit:
```dart
// In posts_state.dart
class PostsRefreshing extends PostsState {}

// In posts_cubit.dart
void refresh() {
  emit(PostsRefreshing());
  loadPosts();
}
```

### Add a new event to BLoC:
```dart
// In post_detail_event.dart
class RefreshPostDetail extends PostDetailEvent {
  final int postId;
  const RefreshPostDetail({required this.postId});
}

// In post_detail_bloc.dart
on<RefreshPostDetail>(_onRefreshPostDetail);

Future<void> _onRefreshPostDetail(
  RefreshPostDetail event,
  Emitter<PostDetailState> emit,
) async {
  // implementation
}
```

### Access dependency anywhere:
```dart
import 'package:template_mobile/core/di/injection_container.dart';

final cubit = getIt<PostsCubit>();
```

## Tips

1. **Always run `flutter pub get`** after modifying pubspec.yaml
2. **Use `const`** constructors for widgets when possible
3. **Implement `props`** in Equatable for proper state comparison
4. **Register Cubits/BLoCs as factories**, not singletons
5. **Keep domain layer pure** - no external dependencies
6. **Test each layer independently**

## API Used

This template uses **JSONPlaceholder** (https://jsonplaceholder.typicode.com/)
- Free fake REST API
- No authentication needed
- Perfect for testing

### Available Endpoints:
- `GET /posts` - Get all posts
- `GET /posts/1` - Get single post
- `GET /users` - Get all users
- `GET /comments` - Get all comments

You can easily extend this template to use these endpoints!

---

**You now have a production-ready Clean Architecture template!** 🚀

Start building your features following the same pattern as the Posts feature.
