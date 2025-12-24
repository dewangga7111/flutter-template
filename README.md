# Flutter Clean Architecture Template

A production-ready Flutter template implementing **Clean Architecture** with **Cubit** state management.

## 🚀 Features

- ✅ **Clean Architecture** - Three-layer separation (Domain, Data, Presentation)
- ✅ **Cubit Pattern** - Consistent state management across all features
- ✅ **Authentication** - Complete auth flow with auto-login
- ✅ **Splash Screen** - 3-second splash with auth check
- ✅ **Dependency Injection** - GetIt for managing dependencies
- ✅ **Offline Support** - Automatic caching with SharedPreferences
- ✅ **Network Awareness** - Automatic fallback to cache when offline
- ✅ **Error Handling** - Either pattern for functional error handling
- ✅ **Working Examples** - Auth, Home, and Posts features

## 📁 Project Structure

```
lib/
├── core/                          # Shared utilities
│   ├── constants/                 # App constants
│   ├── di/                        # Dependency injection
│   ├── error/                     # Error handling
│   ├── network/                   # Network utilities
│   └── usecases/                  # Base use case
│
├── features/                      # Feature modules
│   ├── auth/                      # Authentication feature
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       └── cubit/             # AuthCubit
│   ├── home/                      # Home dashboard feature
│   │   └── presentation/
│   ├── posts/                     # Posts feature
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       └── cubit/             # PostsCubit, PostDetailCubit
│   └── splash/                    # Splash screen feature
│       └── presentation/
│
└── main.dart                      # App entry point
```

## 🎯 Architecture Layers

### 1️⃣ Domain Layer (Business Logic)
Pure business logic with no external dependencies.

**Components:**
- **Entities**: Business objects
- **Repositories**: Abstract contracts
- **Use Cases**: Single-responsibility operations

**Example**: [lib/features/posts/domain/](lib/features/posts/domain/)

### 2️⃣ Data Layer (Data Management)
Handles all data operations.

**Components:**
- **Models**: Data transfer objects with JSON serialization
- **Data Sources**: Remote (API) and Local (Cache)
- **Repositories**: Implementations of domain contracts

**Example**: [lib/features/posts/data/](lib/features/posts/data/)

### 3️⃣ Presentation Layer (UI)
User interface and state management.

**Components:**
- **Cubit**: State management (consistent across all features)
- **Pages**: Screen widgets
- **Widgets**: Reusable components

**Example**: [lib/features/posts/presentation/](lib/features/posts/presentation/)

## 🎨 State Management - Cubit Only

This project uses **Cubit exclusively** for all state management to maintain consistency.

**Why Cubit?**
- ✅ Simpler and more consistent
- ✅ Direct method calls
- ✅ Less boilerplate
- ✅ Sufficient for all use cases

**Example**:
```dart
// Call method directly
context.read<PostsCubit>().loadPosts();
context.read<AuthCubit>().login(email, password);
context.read<PostDetailCubit>().loadPostDetail(1);
```

See [STATE_MANAGEMENT.md](STATE_MANAGEMENT.md) for detailed documentation.

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| flutter_bloc | State management |
| get_it | Dependency injection |
| dio | HTTP client |
| dartz | Functional programming (Either) |
| equatable | Value equality |
| shared_preferences | Local storage |
| internet_connection_checker_plus | Network status |

## 🛠️ Setup

### 1. Get Dependencies
```bash
flutter pub get
```

### 2. Run the App
```bash
# On connected device
flutter run

# On Chrome
flutter run -d chrome

# On specific device
flutter devices
flutter run -d <device-id>
```

## 🎓 Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Detailed architecture explanation
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick reference guide
- **[PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md)** - Complete project overview
- **[STATE_MANAGEMENT.md](STATE_MANAGEMENT.md)** - Cubit-only architecture guide
- **[NAVIGATION_GUIDE.md](NAVIGATION_GUIDE.md)** - Navigation flow guide
- **[SPLASH_SCREEN.md](SPLASH_SCREEN.md)** - Splash screen documentation

## 💡 Usage Examples

### Accessing a Cubit
```dart
BlocProvider(
  create: (_) => getIt<PostsCubit>()..loadPosts(),
  child: PostsPage(),
)
```

### Building UI based on State
```dart
BlocBuilder<PostsCubit, PostsState>(
  builder: (context, state) {
    if (state is PostsLoading) return LoadingWidget();
    if (state is PostsLoaded) return DataWidget(state.posts);
    if (state is PostsError) return ErrorWidget(state.message);
    return InitialWidget();
  },
)
```

### Calling Use Cases
```dart
final result = await getPostsUseCase(NoParams());
result.fold(
  (failure) => emit(PostsError(message: failure.message)),
  (posts) => emit(PostsLoaded(posts: posts)),
);
```

## ✨ Adding New Features

Follow these steps to add a new feature:

### 1. Create Domain Layer
```
features/
└── your_feature/
    └── domain/
        ├── entities/
        ├── repositories/
        └── usecases/
```

### 2. Create Data Layer
```
features/
└── your_feature/
    └── data/
        ├── models/
        ├── datasources/
        └── repositories/
```

### 3. Create Presentation Layer
```
features/
└── your_feature/
    └── presentation/
        ├── cubit/ (or bloc/)
        ├── pages/
        └── widgets/
```

### 4. Register Dependencies
Add to [lib/core/di/injection_container.dart](lib/core/di/injection_container.dart):

```dart
// Cubit/BLoC
getIt.registerFactory(() => YourCubit(useCase: getIt()));

// Use Case
getIt.registerLazySingleton(() => YourUseCase(getIt()));

// Repository
getIt.registerLazySingleton<YourRepository>(
  () => YourRepositoryImpl(dataSource: getIt()),
);

// Data Source
getIt.registerLazySingleton<YourDataSource>(
  () => YourDataSourceImpl(dio: getIt()),
);
```

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Example Unit Test
```dart
test('should get posts from repository', () async {
  // Arrange
  when(mockRepository.getPosts())
    .thenAnswer((_) async => Right(tPosts));

  // Act
  final result = await useCase(NoParams());

  // Assert
  expect(result, Right(tPosts));
  verify(mockRepository.getPosts());
});
```

### Example BLoC Test
```dart
blocTest<PostsCubit, PostsState>(
  'emits [Loading, Loaded] when successful',
  build: () => PostsCubit(getPosts: mockGetPosts),
  act: (cubit) => cubit.loadPosts(),
  expect: () => [
    PostsLoading(),
    PostsLoaded(posts: tPosts),
  ],
);
```

## 📱 Features Included

### 1. Authentication (AuthCubit)
- Login with email/password
- Auto-login on app restart
- Logout functionality
- User session management

### 2. Splash Screen
- 3-second branded splash
- Auto-checks login status
- Smooth navigation

### 3. Home Dashboard
- Personalized welcome
- Quick action cards
- Navigate to Posts
- User menu with logout

### 4. Posts Feature
**Posts List (PostsCubit)**:
- Fetches posts from API
- Caches automatically
- Works offline
- Pull-to-refresh
- Error handling with retry

**Post Detail (PostDetailCubit)**:
- Fetches single post
- Loading, success, and error states
- Retry on failure

## 🌐 API

Uses [JSONPlaceholder](https://jsonplaceholder.typicode.com/) - a free fake REST API.

Change API in [lib/core/constants/api_constants.dart](lib/core/constants/api_constants.dart):
```dart
static const String baseUrl = 'https://your-api.com';
```

## 🔧 Common Commands

```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Check outdated packages
flutter pub outdated
```

## 🎯 Best Practices

1. ✅ Keep Domain layer pure (no external dependencies)
2. ✅ Use Either<Failure, Data> for error handling
3. ✅ One UseCase = One operation
4. ✅ Register BLoCs/Cubits as factories
5. ✅ Use Equatable for value equality
6. ✅ Implement proper `props` in states
7. ✅ Use const constructors where possible

## 📊 Complete App Flow

```
App Start
    ↓
Splash Screen (3s + auth check)
    ↓
├─ Logged in? → Home Page
└─ Not logged in? → Login Page
    ↓
Login (AuthCubit)
    ↓
Home Page
    ↓
Click "Posts" → Posts List (PostsCubit)
    ↓
Click Post → Post Detail (PostDetailCubit)
```

### Data Flow (Clean Architecture)
```
User Interaction
    ↓
Widget → Cubit → UseCase → Repository → DataSource → API/Cache
    ↓       ↓        ↓           ↓            ↓
  State ← Entity ← Model ←──── JSON
    ↓
UI Update
```

## 🤝 Contributing

Feel free to customize this template for your needs!

## 📄 License

This is a template project - use it freely for your projects.

## 🔗 Resources

- [Flutter BLoC Documentation](https://bloclibrary.dev/)
- [Clean Architecture by Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [GetIt Documentation](https://pub.dev/packages/get_it)
- [Dio Documentation](https://pub.dev/packages/dio)

---

**Built with ❤️ using Flutter Clean Architecture**
