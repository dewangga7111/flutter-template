# State Management - Cubit Only

## Architecture Decision

This project uses **Cubit only** for all state management to maintain consistency and simplicity.

## Why Cubit Only?

✅ **Simpler** - Direct method calls instead of events
✅ **Consistent** - One pattern throughout the app
✅ **Less boilerplate** - No event classes needed
✅ **Easier to understand** - Clearer code flow
✅ **Still powerful** - Cubit can handle all our use cases

## BLoC vs Cubit - What We Chose

### ❌ BLoC (Not Used)
```dart
// Requires events
class LoadPostDetail extends PostDetailEvent {}

// Requires event handlers
on<LoadPostDetail>(_onLoadPostDetail);

// Usage is indirect
context.read<PostDetailBloc>().add(LoadPostDetail(postId: 1));
```

### ✅ Cubit (What We Use)
```dart
// Direct method calls
Future<void> loadPostDetail(int postId) async {
  emit(PostDetailLoading());
  // ... logic
}

// Usage is simple
context.read<PostDetailCubit>().loadPostDetail(1);
```

## State Management in This Project

All features use **Cubit** for state management:

### 1. Auth Feature - AuthCubit
**File**: [auth_cubit.dart](lib/features/auth/presentation/cubit/auth_cubit.dart)

**Methods**:
- `checkAuthStatus()` - Check if user is logged in
- `login(email, password)` - Login user
- `logout()` - Logout user

**States**:
- `AuthInitial`
- `AuthLoading`
- `AuthAuthenticated`
- `AuthUnauthenticated`
- `AuthError`

**Used in**:
- Splash Page
- Login Page
- Home Page

### 2. Posts List Feature - PostsCubit
**File**: [posts_cubit.dart](lib/features/posts/presentation/cubit/posts_cubit.dart)

**Methods**:
- `loadPosts()` - Fetch all posts
- `refresh()` - Refresh posts list

**States**:
- `PostsInitial`
- `PostsLoading`
- `PostsLoaded`
- `PostsError`

**Used in**:
- Posts Page

### 3. Post Detail Feature - PostDetailCubit
**File**: [post_detail_cubit.dart](lib/features/posts/presentation/cubit/post_detail_cubit.dart)

**Methods**:
- `loadPostDetail(postId)` - Fetch single post

**States**:
- `PostDetailInitial`
- `PostDetailLoading`
- `PostDetailLoaded`
- `PostDetailError`

**Used in**:
- Post Detail Page

## Cubit Pattern

All Cubits follow the same pattern:

### 1. Define States
```dart
// States are immutable classes
abstract class MyState extends Equatable {}

class MyInitial extends MyState {}
class MyLoading extends MyState {}
class MyLoaded extends MyState {
  final Data data;
  const MyLoaded({required this.data});
}
class MyError extends MyState {
  final String message;
  const MyError({required this.message});
}
```

### 2. Create Cubit
```dart
class MyCubit extends Cubit<MyState> {
  final MyUseCase useCase;

  MyCubit({required this.useCase}) : super(MyInitial());

  Future<void> loadData() async {
    emit(MyLoading());

    final result = await useCase(NoParams());

    result.fold(
      (failure) => emit(MyError(message: failure.message)),
      (data) => emit(MyLoaded(data: data)),
    );
  }
}
```

### 3. Use in UI
```dart
// Provide the Cubit
BlocProvider(
  create: (_) => getIt<MyCubit>()..loadData(),
  child: MyPage(),
)

// Listen to state changes
BlocBuilder<MyCubit, MyState>(
  builder: (context, state) {
    if (state is MyLoading) return LoadingWidget();
    if (state is MyLoaded) return DataWidget(state.data);
    if (state is MyError) return ErrorWidget(state.message);
    return InitialWidget();
  },
)

// Call methods
context.read<MyCubit>().loadData();
```

## Common Cubit Patterns in This Project

### Pattern 1: Simple State Transition
```dart
void refresh() {
  loadPosts(); // Call existing method
}
```

### Pattern 2: With Parameters
```dart
Future<void> login(String email, String password) async {
  emit(AuthLoading());

  final result = await loginUseCase(
    LoginParams(email: email, password: password),
  );

  result.fold(
    (failure) => emit(AuthError(message: failure.message)),
    (user) => emit(AuthAuthenticated(user: user)),
  );
}
```

### Pattern 3: Multiple State Checks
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

## Dependency Injection

All Cubits are registered as **factories** in GetIt:

```dart
// Register Cubit (Factory - new instance each time)
getIt.registerFactory(
  () => AuthCubit(
    loginUseCase: getIt(),
    logoutUseCase: getIt(),
    getCurrentUserUseCase: getIt(),
  ),
);

// Register UseCases (Singleton - reused)
getIt.registerLazySingleton(() => Login(getIt()));
```

## Testing Cubits

Cubits are easy to test with `bloc_test`:

```dart
blocTest<MyCubit, MyState>(
  'emits [Loading, Loaded] when data loads successfully',
  build: () => MyCubit(useCase: mockUseCase),
  act: (cubit) => cubit.loadData(),
  expect: () => [
    MyLoading(),
    MyLoaded(data: testData),
  ],
);
```

## Files Removed

The old BLoC files have been replaced with Cubit:

**Removed** (BLoC approach):
- ❌ `post_detail_bloc.dart`
- ❌ `post_detail_event.dart`
- ❌ `post_detail_state.dart` (in bloc folder)

**Replaced with** (Cubit approach):
- ✅ `post_detail_cubit.dart`
- ✅ `post_detail_state.dart` (in cubit folder)

## Project Structure

```
lib/features/{feature}/presentation/
├── cubit/
│   ├── {feature}_cubit.dart    # State management logic
│   └── {feature}_state.dart    # State definitions
├── pages/
│   └── {feature}_page.dart     # UI that uses the Cubit
└── widgets/
    └── {feature}_widget.dart   # Reusable components
```

## Benefits of This Approach

1. **Consistency**: All features use the same pattern
2. **Simplicity**: Less code, easier to understand
3. **Maintainability**: One pattern to learn and maintain
4. **Scalability**: Easy to add new features
5. **Testability**: Simple to test with bloc_test

## When to Use BLoC vs Cubit

Since we're using **Cubit only**, here's when you might consider BLoC in other projects:

**Use Cubit when** (Our approach):
- ✅ Simple state management
- ✅ Direct method calls are sufficient
- ✅ You want less boilerplate
- ✅ Team prefers simplicity

**Use BLoC when** (Not in this project):
- Event tracking is critical
- You need event transformation (debounce, throttle)
- Complex event handling required
- Event sourcing needed

## Summary

**This project uses Cubit exclusively** for state management because:
- It's simpler and clearer
- It reduces boilerplate
- It's sufficient for all our use cases
- It maintains consistency across the codebase

All state management follows the **Cubit pattern** with clean architecture principles.
