# Quick Reference Guide

## BLoC vs Cubit - When to Use?

### Use Cubit When:
- ✅ Simple state management
- ✅ Direct method calls (e.g., `loadData()`)
- ✅ No need to track events
- ✅ Less boilerplate preferred

**Example**:
```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void increment() => emit(state + 1);
  void decrement() => emit(state - 1);
}

// Usage
context.read<CounterCubit>().increment();
```

### Use BLoC When:
- ✅ Complex state management
- ✅ Need event tracking/logging
- ✅ Multiple events can trigger same state
- ✅ Event sourcing needed
- ✅ Need to know what triggered a state change

**Example**:
```dart
class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<Increment>((event, emit) => emit(state + 1));
    on<Decrement>((event, emit) => emit(state - 1));
  }
}

// Usage
context.read<CounterBloc>().add(Increment());
```

## Dependency Injection Cheat Sheet

### Registration Types

```dart
// Factory - New instance every time
getIt.registerFactory(() => PostsCubit(getPosts: getIt()));

// Lazy Singleton - Single instance, created when first needed
getIt.registerLazySingleton(() => GetPosts(getIt()));

// Singleton - Single instance, created immediately
final prefs = await SharedPreferences.getInstance();
getIt.registerSingleton(prefs);
```

### Accessing Dependencies

```dart
// Method 1: Direct access
final cubit = getIt<PostsCubit>();

// Method 2: In widget
BlocProvider(
  create: (_) => getIt<PostsCubit>(),
  child: MyWidget(),
)
```

## Clean Architecture Checklist

### Adding a New Feature

- [ ] **Domain Layer**
  - [ ] Create entity in `domain/entities/`
  - [ ] Create repository interface in `domain/repositories/`
  - [ ] Create use case in `domain/usecases/`

- [ ] **Data Layer**
  - [ ] Create model in `data/models/` (extends entity)
  - [ ] Create remote data source in `data/datasources/`
  - [ ] Create local data source (if needed)
  - [ ] Create repository implementation in `data/repositories/`

- [ ] **Presentation Layer**
  - [ ] Create states in `presentation/cubit/` or `presentation/bloc/`
  - [ ] Create events (if using BLoC)
  - [ ] Create Cubit/BLoC
  - [ ] Create pages in `presentation/pages/`
  - [ ] Create widgets in `presentation/widgets/`

- [ ] **Dependency Injection**
  - [ ] Register Cubit/BLoC (Factory)
  - [ ] Register UseCases (LazySingleton)
  - [ ] Register Repository (LazySingleton)
  - [ ] Register DataSources (LazySingleton)

## Common Patterns

### 1. State Pattern
```dart
abstract class MyState extends Equatable {}

class MyInitial extends MyState {}
class MyLoading extends MyState {}
class MyLoaded extends MyState {
  final Data data;
  MyLoaded(this.data);
  @override
  List<Object> get props => [data];
}
class MyError extends MyState {
  final String message;
  MyError(this.message);
  @override
  List<Object> get props => [message];
}
```

### 2. BlocBuilder Pattern
```dart
BlocBuilder<MyCubit, MyState>(
  builder: (context, state) {
    if (state is MyLoading) return LoadingWidget();
    if (state is MyLoaded) return DataWidget(state.data);
    if (state is MyError) return ErrorWidget(state.message);
    return InitialWidget();
  },
)
```

### 3. BlocProvider Pattern
```dart
BlocProvider(
  create: (context) => getIt<MyCubit>()..loadData(),
  child: MyPage(),
)
```

### 4. MultiBlocProvider Pattern
```dart
MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => getIt<Cubit1>()),
    BlocProvider(create: (_) => getIt<Cubit2>()),
  ],
  child: MyPage(),
)
```

### 5. Repository Pattern
```dart
@override
Future<Either<Failure, Data>> getData() async {
  if (await networkInfo.isConnected) {
    try {
      final remoteData = await remoteDataSource.getData();
      await localDataSource.cacheData(remoteData);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  } else {
    try {
      final localData = await localDataSource.getCachedData();
      return Right(localData);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
```

### 6. UseCase Pattern
```dart
class GetData implements UseCase<Data, DataParams> {
  final Repository repository;

  GetData(this.repository);

  @override
  Future<Either<Failure, Data>> call(DataParams params) {
    return repository.getData(params.id);
  }
}
```

## File Naming Conventions

### Entities
- `user.dart`, `post.dart`, `product.dart`
- Plain nouns

### Models
- `user_model.dart`, `post_model.dart`
- Noun + `_model`

### Repositories
- `user_repository.dart` (interface)
- `user_repository_impl.dart` (implementation)

### Use Cases
- `get_user.dart`, `login_user.dart`, `delete_post.dart`
- Verb + noun

### Data Sources
- `user_remote_data_source.dart`
- `user_local_data_source.dart`

### Cubits
- `users_cubit.dart`, `user_cubit.dart`
- `users_state.dart`, `user_state.dart`

### BLoCs
- `user_bloc.dart`
- `user_event.dart`
- `user_state.dart`

### Pages
- `home_page.dart`, `login_page.dart`
- Noun + `_page`

### Widgets
- `user_card.dart`, `post_item.dart`
- Descriptive noun

## Error Handling

### In Data Layer
```dart
try {
  final response = await dio.get('/endpoint');
  return Model.fromJson(response.data);
} catch (e) {
  throw ServerException('Error message');
}
```

### In Repository
```dart
try {
  final data = await remoteDataSource.getData();
  return Right(data);
} on ServerException catch (e) {
  return Left(ServerFailure(e.message));
}
```

### In Presentation
```dart
final result = await useCase(params);
result.fold(
  (failure) => emit(ErrorState(failure.message)),
  (data) => emit(LoadedState(data)),
);
```

## Testing

### Unit Test - UseCase
```dart
test('should get data from repository', () async {
  // Arrange
  when(mockRepository.getData()).thenAnswer((_) async => Right(tData));

  // Act
  final result = await useCase(NoParams());

  // Assert
  expect(result, Right(tData));
  verify(mockRepository.getData());
});
```

### BLoC Test
```dart
blocTest<MyCubit, MyState>(
  'emits [Loading, Loaded] when data is fetched successfully',
  build: () => MyCubit(getUseCase: mockGetUseCase),
  act: (cubit) => cubit.loadData(),
  expect: () => [
    MyLoading(),
    MyLoaded(tData),
  ],
);
```

## Useful Commands

```bash
# Get dependencies
flutter pub get

# Run code generation (if using freezed, json_serializable)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for changes
flutter pub run build_runner watch

# Run app
flutter run

# Run tests
flutter test

# Run specific test
flutter test test/features/posts/domain/usecases/get_posts_test.dart

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Check for outdated packages
flutter pub outdated
```

## Common Issues & Solutions

### Issue: "The method doesn't override an inherited getter"
**Solution**: Run `flutter pub get` to fetch dependencies

### Issue: "Target of URI doesn't exist"
**Solution**: The file is not created yet or path is wrong

### Issue: Circular dependency
**Solution**: Check your dependency injection order, register dependencies bottom-up

### Issue: State not updating
**Solution**: Make sure you're using `Equatable` and implementing `props`

### Issue: BLoC/Cubit not accessible
**Solution**: Wrap widget with `BlocProvider`

## Performance Tips

1. **Use `const` constructors** where possible
2. **Register Cubits/BLoCs as Factories** (not singletons)
3. **Use BlocBuilder** only where needed, not for entire page
4. **Implement proper `props`** in Equatable for state comparison
5. **Close streams** in dispose methods
6. **Cache data locally** for offline support
7. **Use pagination** for large lists

## Project Structure at a Glance

```
Domain (What?)          Data (How?)              Presentation (Show!)
    │                       │                           │
Entities  ←────Model────────┤                           │
    │                       │                           │
Repository Interface        │                           │
    │                       │                           │
    │              Repository Impl                      │
    │                       │                           │
    │                  DataSources                      │
    │                 (Remote/Local)                    │
    │                       │                           │
UseCases ────────────────────────────────────→ BLoC/Cubit
                                                        │
                                                     Pages
                                                        │
                                                    Widgets
```
