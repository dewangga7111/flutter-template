# Flutter Clean Architecture Template

A production-ready Flutter template implementing **Clean Architecture** with **BLoC** and **Cubit** state management patterns.

## 🚀 Features

- ✅ **Clean Architecture** - Three-layer separation (Domain, Data, Presentation)
- ✅ **BLoC Pattern** - Event-driven state management example
- ✅ **Cubit Pattern** - Simplified state management example
- ✅ **Dependency Injection** - GetIt for managing dependencies
- ✅ **Offline Support** - Automatic caching with SharedPreferences
- ✅ **Network Awareness** - Automatic fallback to cache when offline
- ✅ **Error Handling** - Either pattern for functional error handling
- ✅ **Working Example** - Posts feature demonstrating all concepts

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
│   └── posts/
│       ├── data/                  # Data layer
│       │   ├── datasources/       # Remote & Local data sources
│       │   ├── models/            # Data models
│       │   └── repositories/      # Repository implementations
│       ├── domain/                # Domain layer
│       │   ├── entities/          # Business entities
│       │   ├── repositories/      # Repository interfaces
│       │   └── usecases/          # Use cases
│       └── presentation/          # Presentation layer
│           ├── bloc/              # BLoC (event-driven)
│           ├── cubit/             # Cubit (method-driven)
│           ├── pages/             # UI pages
│           └── widgets/           # Reusable widgets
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
- **BLoC/Cubit**: State management
- **Pages**: Screen widgets
- **Widgets**: Reusable components

**Example**: [lib/features/posts/presentation/](lib/features/posts/presentation/)

## 🎨 BLoC vs Cubit

### Cubit (Simpler)
Used for straightforward state management.

**Example**: Posts List Page
```dart
// Call method directly
context.read<PostsCubit>().loadPosts();
```

### BLoC (Event-driven)
Used for complex state management with event tracking.

**Example**: Post Detail Page
```dart
// Dispatch event
context.read<PostDetailBloc>().add(LoadPostDetail(postId: 1));
```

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

## 📱 Example Feature: Posts

The template includes a complete **Posts** feature demonstrating:

### Posts List Page (Cubit)
- Fetches posts from API
- Caches automatically
- Works offline
- Pull-to-refresh
- Error handling with retry

### Post Detail Page (BLoC)
- Fetches single post
- Event-driven state management
- Loading, success, and error states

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

## 📊 Data Flow

```
User Interaction
    ↓
  Widget
    ↓
BLoC/Cubit → UseCase → Repository → DataSource → API/Cache
    ↓           ↓           ↓            ↓
  State ←── Entity ←── Model ←──── JSON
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
