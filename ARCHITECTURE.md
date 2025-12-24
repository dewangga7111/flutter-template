# Clean Architecture with BLoC and Cubit

This project demonstrates **Clean Architecture** implementation in Flutter with both **BLoC** and **Cubit** for state management.

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart          # API configuration
│   ├── di/
│   │   └── injection_container.dart    # Dependency Injection setup
│   ├── error/
│   │   ├── exceptions.dart             # Exception classes
│   │   └── failures.dart               # Failure classes
│   ├── network/
│   │   └── network_info.dart           # Network connectivity checker
│   └── usecases/
│       └── usecase.dart                # Base UseCase class
│
├── features/
│   └── posts/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── post_local_data_source.dart    # Local storage (Cache)
│       │   │   └── post_remote_data_source.dart   # API calls
│       │   ├── models/
│       │   │   └── post_model.dart                # Data model with JSON
│       │   └── repositories/
│       │       └── post_repository_impl.dart      # Repository implementation
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   └── post.dart                      # Business entity
│       │   ├── repositories/
│       │   │   └── post_repository.dart           # Repository interface
│       │   └── usecases/
│       │       ├── get_post.dart                  # Single post use case
│       │       └── get_posts.dart                 # List posts use case
│       │
│       └── presentation/
│           ├── bloc/                              # BLoC Example
│           │   ├── post_detail_bloc.dart
│           │   ├── post_detail_event.dart
│           │   └── post_detail_state.dart
│           ├── cubit/                             # Cubit Example
│           │   ├── posts_cubit.dart
│           │   └── posts_state.dart
│           ├── pages/
│           │   ├── post_detail_page.dart          # Detail page (uses BLoC)
│           │   └── posts_page.dart                # List page (uses Cubit)
│           └── widgets/
│               └── post_card.dart                 # Reusable widget
│
└── main.dart
```

## Architecture Layers

### 1. Domain Layer (Business Logic)
**Location**: `lib/features/posts/domain/`

The core of the application, containing pure business logic.

#### Entities
- Plain Dart classes representing business objects
- No dependencies on other layers
- Example: [post.dart](lib/features/posts/domain/entities/post.dart)

#### Repositories (Interfaces)
- Abstract classes defining data operations
- Contracts that Data layer must implement
- Example: [post_repository.dart](lib/features/posts/domain/repositories/post_repository.dart)

#### Use Cases
- Single responsibility business operations
- Each use case = one specific task
- Example: [get_posts.dart](lib/features/posts/domain/usecases/get_posts.dart)

### 2. Data Layer (Data Management)
**Location**: `lib/features/posts/data/`

Handles all data operations.

#### Models
- Extend Domain entities
- Handle JSON serialization/deserialization
- Convert between Model ↔️ Entity
- Example: [post_model.dart](lib/features/posts/data/models/post_model.dart)

#### Data Sources
- **Remote**: API calls using Dio
- **Local**: Cache using SharedPreferences
- Examples:
  - [post_remote_data_source.dart](lib/features/posts/data/datasources/post_remote_data_source.dart)
  - [post_local_data_source.dart](lib/features/posts/data/datasources/post_local_data_source.dart)

#### Repository Implementation
- Implements Domain repository interfaces
- Decides between remote/local data sources
- Handles offline capability
- Converts Models to Entities
- Example: [post_repository_impl.dart](lib/features/posts/data/repositories/post_repository_impl.dart)

### 3. Presentation Layer (UI)
**Location**: `lib/features/posts/presentation/`

Everything user-facing.

#### BLoC (Business Logic Component)
Used for complex state management with event tracking.

**When to use BLoC:**
- Complex state transitions
- Need to track events
- Multiple events can trigger same state
- Event sourcing requirements

**Example**: [post_detail_bloc.dart](lib/features/posts/presentation/bloc/post_detail_bloc.dart)

```dart
// Event -> BLoC -> State
context.read<PostDetailBloc>().add(LoadPostDetail(postId: 1));
```

#### Cubit
Simplified version of BLoC for straightforward state management.

**When to use Cubit:**
- Simple state management
- Straightforward state transitions
- No need for event tracking
- Less boilerplate needed

**Example**: [posts_cubit.dart](lib/features/posts/presentation/cubit/posts_cubit.dart)

```dart
// Method -> Cubit -> State
context.read<PostsCubit>().loadPosts();
```

#### Pages & Widgets
- **Pages**: Full screens
- **Widgets**: Reusable components
- Use BlocProvider to inject state management
- Use BlocBuilder to react to state changes

## Data Flow

```
User Interaction
      ↓
  [UI Widget]
      ↓
 [BLoC/Cubit] ──calls──> [UseCase]
      ↓                       ↓
      ↓                 [Repository Interface]
      ↓                       ↓
      ↓                 [Repository Impl]
      ↓                       ↓
      ↓              ┌────────┴────────┐
      ↓              ↓                 ↓
      ↓        [Remote DS]        [Local DS]
      ↓              ↓                 ↓
      ↓           [API]            [Cache]
      ↓              ↓                 ↓
      ↓         [Model] ──converts──> [Entity]
      ↓              ↓
      ↓         [Success/Failure]
      ↓              ↓
   [New State] <─────┘
      ↓
  [UI Updates]
```

## Dependency Injection

**File**: [injection_container.dart](lib/core/di/injection_container.dart)

Using **GetIt** for dependency injection:

```dart
// Register dependencies
getIt.registerFactory(() => PostsCubit(getPosts: getIt()));
getIt.registerLazySingleton(() => GetPosts(getIt()));
getIt.registerLazySingleton<PostRepository>(() => PostRepositoryImpl(...));

// Access dependencies
final cubit = getIt<PostsCubit>();
```

### Registration Types:
- **registerFactory()**: Creates new instance every time
- **registerLazySingleton()**: Single instance, created when first accessed
- **registerSingleton()**: Single instance, created immediately

## Error Handling

### Exceptions (Data Layer)
- Thrown by data sources
- Example: `ServerException`, `CacheException`

### Failures (Domain Layer)
- Returned by repositories using `Either<Failure, Data>`
- Example: `ServerFailure`, `CacheFailure`, `NetworkFailure`

```dart
// Repository returns Either
Future<Either<Failure, List<Post>>> getPosts();

// Usage in BLoC/Cubit
final result = await getPosts(NoParams());
result.fold(
  (failure) => emit(ErrorState(failure.message)),
  (posts) => emit(SuccessState(posts)),
);
```

## Features Demonstrated

### Posts List Page (Cubit Example)
- Fetches list of posts from API
- Caches data locally
- Works offline using cached data
- Pull-to-refresh functionality
- Error handling with retry

### Post Detail Page (BLoC Example)
- Fetches single post by ID
- Event-driven architecture
- Loading, success, and error states

## Key Packages Used

| Package | Purpose |
|---------|---------|
| flutter_bloc | State management (BLoC & Cubit) |
| get_it | Dependency injection |
| dio | HTTP client for API calls |
| dartz | Functional programming (Either type) |
| equatable | Value equality for objects |
| shared_preferences | Local storage/cache |
| internet_connection_checker_plus | Network connectivity |

## Adding a New Feature

Follow these steps to add a new feature:

### 1. Create Domain Layer
```dart
// entities/user.dart
class User {
  final String id;
  final String name;
  User({required this.id, required this.name});
}

// repositories/user_repository.dart
abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String id);
}

// usecases/get_user.dart
class GetUser implements UseCase<User, UserParams> {
  final UserRepository repository;
  GetUser(this.repository);

  @override
  Future<Either<Failure, User>> call(UserParams params) {
    return repository.getUser(params.id);
  }
}
```

### 2. Create Data Layer
```dart
// models/user_model.dart
class UserModel extends User {
  factory UserModel.fromJson(Map<String, dynamic> json) {...}
  Map<String, dynamic> toJson() {...}
}

// datasources/user_remote_data_source.dart
abstract class UserRemoteDataSource {
  Future<UserModel> getUser(String id);
}

// repositories/user_repository_impl.dart
class UserRepositoryImpl implements UserRepository {
  @override
  Future<Either<Failure, User>> getUser(String id) {...}
}
```

### 3. Create Presentation Layer
```dart
// cubit/user_cubit.dart
class UserCubit extends Cubit<UserState> {
  final GetUser getUser;

  void loadUser(String id) async {
    emit(UserLoading());
    final result = await getUser(UserParams(id: id));
    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserLoaded(user)),
    );
  }
}

// pages/user_page.dart
class UserPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state is UserLoading) return LoadingWidget();
        if (state is UserLoaded) return UserWidget(state.user);
        if (state is UserError) return ErrorWidget(state.message);
        return EmptyWidget();
      },
    );
  }
}
```

### 4. Register in Dependency Injection
```dart
// injection_container.dart
void init() {
  // Cubit
  getIt.registerFactory(() => UserCubit(getUser: getIt()));

  // UseCase
  getIt.registerLazySingleton(() => GetUser(getIt()));

  // Repository
  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: getIt()),
  );

  // Data Source
  getIt.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dio: getIt()),
  );
}
```

## Testing Strategy

### Unit Tests
- Test each layer independently
- Mock dependencies using Mockito
- Test use cases, repositories, BLoCs/Cubits

### Widget Tests
- Test UI components
- Mock BLoCs/Cubits using bloc_test

### Integration Tests
- Test complete features end-to-end

## Best Practices

1. **Keep Domain layer pure** - No external dependencies
2. **Use Either for error handling** - No try-catch in presentation
3. **Single Responsibility** - One UseCase = One operation
4. **Dependency Inversion** - Depend on abstractions, not implementations
5. **Immutable states** - Use Equatable for value equality
6. **Separation of Concerns** - Each layer has specific responsibility

## Running the App

```bash
# Get dependencies
flutter pub get

# Run on connected device
flutter run

# Run tests
flutter test
```

## API Used

This demo uses [JSONPlaceholder](https://jsonplaceholder.typicode.com/) - a free fake API for testing.

## Next Steps

To extend this template:
1. Add authentication feature
2. Implement local database (Hive/Floor)
3. Add integration tests
4. Implement error logging (Sentry/Firebase Crashlytics)
5. Add analytics
6. Implement CI/CD pipeline

## Resources

- [Flutter BLoC Documentation](https://bloclibrary.dev/)
- [Clean Architecture by Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Reso Coder Clean Architecture Tutorial](https://resocoder.com/flutter-clean-architecture-tdd/)
