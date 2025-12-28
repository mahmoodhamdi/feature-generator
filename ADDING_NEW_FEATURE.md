# دليل إضافة ميزة جديدة - Adding New Feature Guide

هذا الدليل يشرح خطوة بخطوة كيفية إضافة ميزة جديدة للمشروع.

---

## الطريقة 1: استخدام أداة Feature Generator (الأسهل)

### الخطوة 1: تشغيل الأداة

```bash
# من مجلد المشروع الرئيسي
dart run tools/flutter_feature_generator/bin/fgen.dart user_profile

# أو إذا ثبتت الأداة globally
fgen user_profile
```

### الخيارات المتاحة

```bash
# Feature بسيط
fgen user_profile

# مع Pagination
fgen product --pagination

# مع Hive (Local Storage)
fgen order --hive

# مع Freezed
fgen booking --freezed

# مع كل الخيارات
fgen payment --pagination --hive --freezed

# الوضع التفاعلي
fgen -i
```

### الخطوة 2: بعد إنشاء الـ Feature

1. **أضف Endpoint** في `lib/core/api/end_points.dart`:
```dart
static const String userProfiles = '$_api/user-profiles';
static String userProfileById(String id) => '$_api/user-profiles/$id';
```

2. **سجل الـ Feature** في `lib/core/dependency_injection/service_locator.dart`:
```dart
import 'package:suadi_host/features/user_profile/di/user_profile_di.dart';

Future<void> initializeServiceLocator() async {
  setupCoreDI();
  setupSettingsDI();
  UserProfileDI.register(); // أضف هذا السطر
}
```

3. **أضف Route** في `lib/core/routes/app_router.dart`:
```dart
GoRoute(
  path: '/user-profile',
  name: 'userProfile',
  builder: (context, state) => const UserProfileScreen(),
),
```

4. **إذا استخدمت Freezed أو Hive**, شغل:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

راجع [HOW_TO_USE.md](../tools/flutter_feature_generator/HOW_TO_USE.md) للتفاصيل الكاملة.

---

## الطريقة 2: إنشاء يدوي

### الخطوة 1: إنشاء هيكل المجلدات

```
lib/features/user_profile/
├── data/
│   ├── datasources/
│   ├── models/
│   ├── mappers/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   ├── cubit/
│   ├── screens/
│   └── widgets/
└── di/
```

### الخطوة 2: Domain Layer

#### 2.1 إنشاء Entity

```dart
// lib/features/user_profile/domain/entities/user_profile_entity.dart
class UserProfileEntity {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final DateTime createdAt;

  const UserProfileEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
}
```

#### 2.2 إنشاء Repository Interface

```dart
// lib/features/user_profile/domain/repositories/i_user_profile_repository.dart
import 'package:dartz/dartz.dart';
import 'package:suadi_host/core/api/failure.dart';
import '../entities/user_profile_entity.dart';

abstract class IUserProfileRepository {
  /// Get all user profiles with optional force refresh
  Future<Either<Failure, List<UserProfileEntity>>> getAllUserProfiles({
    bool forceRefresh = false,
  });

  /// Get user profile by ID
  Future<Either<Failure, UserProfileEntity>> getUserProfileById(String id);

  /// Create new user profile
  Future<Either<Failure, UserProfileEntity>> createUserProfile(
    UserProfileEntity profile,
  );

  /// Update existing user profile
  Future<Either<Failure, UserProfileEntity>> updateUserProfile(
    UserProfileEntity profile,
  );

  /// Delete user profile
  Future<Either<Failure, void>> deleteUserProfile(String id);
}
```

#### 2.3 إنشاء Use Cases

```dart
// lib/features/user_profile/domain/usecases/get_all_user_profiles_usecase.dart
import 'package:dartz/dartz.dart';
import 'package:suadi_host/core/api/failure.dart';
import 'package:suadi_host/core/base/use_case.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/i_user_profile_repository.dart';

class GetAllUserProfilesUseCase
    implements UseCase<List<UserProfileEntity>, RefreshParams> {
  GetAllUserProfilesUseCase(this._repository);

  final IUserProfileRepository _repository;

  @override
  Future<Either<Failure, List<UserProfileEntity>>> call(RefreshParams params) {
    return _repository.getAllUserProfiles(forceRefresh: params.forceRefresh);
  }
}
```

```dart
// lib/features/user_profile/domain/usecases/get_user_profile_by_id_usecase.dart
import 'package:dartz/dartz.dart';
import 'package:suadi_host/core/api/failure.dart';
import 'package:suadi_host/core/base/use_case.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/i_user_profile_repository.dart';

class GetUserProfileByIdUseCase implements UseCase<UserProfileEntity, IdParams> {
  GetUserProfileByIdUseCase(this._repository);

  final IUserProfileRepository _repository;

  @override
  Future<Either<Failure, UserProfileEntity>> call(IdParams params) {
    return _repository.getUserProfileById(params.id);
  }
}
```

#### 2.4 Barrel File للـ Use Cases

```dart
// lib/features/user_profile/domain/usecases/usecases.dart
export 'get_all_user_profiles_usecase.dart';
export 'get_user_profile_by_id_usecase.dart';
export 'create_user_profile_usecase.dart';
export 'update_user_profile_usecase.dart';
export 'delete_user_profile_usecase.dart';
```

### الخطوة 3: Data Layer

#### 3.1 إنشاء Model

```dart
// lib/features/user_profile/data/models/user_profile_model.dart
import 'package:hive_flutter/hive_flutter.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 10) // استخدم typeId فريد
class UserProfileModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String firstName;

  @HiveField(2)
  final String lastName;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String? avatarUrl;

  @HiveField(5)
  final DateTime createdAt;

  UserProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'avatarUrl': avatarUrl,
    'createdAt': createdAt.toIso8601String(),
  };
}
```

#### 3.2 إنشاء Mapper

```dart
// lib/features/user_profile/data/mappers/user_profile_mapper.dart
import 'package:suadi_host/core/base/mapper.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../models/user_profile_model.dart';

class UserProfileMapper extends Mapper<UserProfileEntity, UserProfileModel> {
  @override
  UserProfileEntity toEntity(UserProfileModel model) {
    return UserProfileEntity(
      id: model.id,
      firstName: model.firstName,
      lastName: model.lastName,
      email: model.email,
      avatarUrl: model.avatarUrl,
      createdAt: model.createdAt,
    );
  }

  @override
  UserProfileModel toModel(UserProfileEntity entity) {
    return UserProfileModel(
      id: entity.id,
      firstName: entity.firstName,
      lastName: entity.lastName,
      email: entity.email,
      avatarUrl: entity.avatarUrl,
      createdAt: entity.createdAt,
    );
  }
}
```

#### 3.3 إنشاء Data Source

```dart
// lib/features/user_profile/data/datasources/user_profile_remote_datasource.dart
import 'package:suadi_host/core/api/dio_consumer/dio_consumer.dart';
import 'package:suadi_host/core/api/end_points.dart';
import '../models/user_profile_model.dart';

abstract class UserProfileRemoteDataSource {
  Future<List<UserProfileModel>> getAllUserProfiles();
  Future<UserProfileModel> getUserProfileById(String id);
  Future<UserProfileModel> createUserProfile(UserProfileModel profile);
  Future<UserProfileModel> updateUserProfile(UserProfileModel profile);
  Future<void> deleteUserProfile(String id);
}

class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  UserProfileRemoteDataSourceImpl({required this.dioConsumer});

  final DioConsumer dioConsumer;

  @override
  Future<List<UserProfileModel>> getAllUserProfiles() async {
    final response = await dioConsumer.get(EndPoints.userProfiles);
    final data = response.data['data'] as List;
    return data.map((json) => UserProfileModel.fromJson(json)).toList();
  }

  @override
  Future<UserProfileModel> getUserProfileById(String id) async {
    final response = await dioConsumer.get(EndPoints.userProfileById(id));
    return UserProfileModel.fromJson(response.data['data']);
  }

  @override
  Future<UserProfileModel> createUserProfile(UserProfileModel profile) async {
    final response = await dioConsumer.post(
      EndPoints.userProfiles,
      body: profile.toJson(),
    );
    return UserProfileModel.fromJson(response.data['data']);
  }

  @override
  Future<UserProfileModel> updateUserProfile(UserProfileModel profile) async {
    final response = await dioConsumer.put(
      EndPoints.userProfileById(profile.id),
      body: profile.toJson(),
    );
    return UserProfileModel.fromJson(response.data['data']);
  }

  @override
  Future<void> deleteUserProfile(String id) async {
    await dioConsumer.delete(EndPoints.userProfileById(id));
  }
}
```

#### 3.4 إنشاء Repository Implementation

```dart
// lib/features/user_profile/data/repositories/user_profile_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:suadi_host/core/api/failure.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/i_user_profile_repository.dart';
import '../datasources/user_profile_remote_datasource.dart';
import '../mappers/user_profile_mapper.dart';
import '../models/user_profile_model.dart';

class UserProfileRepositoryImpl implements IUserProfileRepository {
  UserProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.userProfileBox,
    required this.mapper,
  });

  final UserProfileRemoteDataSource remoteDataSource;
  final Box<UserProfileModel> userProfileBox;
  final UserProfileMapper mapper;

  @override
  Future<Either<Failure, List<UserProfileEntity>>> getAllUserProfiles({
    bool forceRefresh = false,
  }) async {
    try {
      // Return cached data if available and not forcing refresh
      if (!forceRefresh && userProfileBox.isNotEmpty) {
        final cached = userProfileBox.values.toList();
        return Right(mapper.toEntityList(cached));
      }

      // Fetch from remote
      final models = await remoteDataSource.getAllUserProfiles();

      // Cache the data
      await userProfileBox.clear();
      await userProfileBox.addAll(models);

      return Right(mapper.toEntityList(models));
    } on Exception catch (e) {
      // Return cached data on error if available
      if (userProfileBox.isNotEmpty) {
        return Right(mapper.toEntityList(userProfileBox.values.toList()));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> getUserProfileById(
    String id,
  ) async {
    try {
      final model = await remoteDataSource.getUserProfileById(id);
      return Right(mapper.toEntity(model));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> createUserProfile(
    UserProfileEntity profile,
  ) async {
    try {
      final model = mapper.toModel(profile);
      final created = await remoteDataSource.createUserProfile(model);
      await userProfileBox.add(created);
      return Right(mapper.toEntity(created));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> updateUserProfile(
    UserProfileEntity profile,
  ) async {
    try {
      final model = mapper.toModel(profile);
      final updated = await remoteDataSource.updateUserProfile(model);

      // Update cache
      final index = userProfileBox.values.toList().indexWhere(
        (m) => m.id == profile.id,
      );
      if (index != -1) {
        await userProfileBox.putAt(index, updated);
      }

      return Right(mapper.toEntity(updated));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserProfile(String id) async {
    try {
      await remoteDataSource.deleteUserProfile(id);

      // Remove from cache
      final index = userProfileBox.values.toList().indexWhere(
        (m) => m.id == id,
      );
      if (index != -1) {
        await userProfileBox.deleteAt(index);
      }

      return const Right(null);
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
```

### الخطوة 4: Presentation Layer

#### 4.1 إنشاء State

```dart
// lib/features/user_profile/presentation/cubit/user_profile_state.dart
import '../../domain/entities/user_profile_entity.dart';

abstract class UserProfileState {
  const UserProfileState();
}

class UserProfileInitial extends UserProfileState {
  const UserProfileInitial();
}

class UserProfileLoading extends UserProfileState {
  const UserProfileLoading();
}

class UserProfileLoaded extends UserProfileState {
  final List<UserProfileEntity> profiles;

  const UserProfileLoaded(this.profiles);

  UserProfileLoaded copyWith({List<UserProfileEntity>? profiles}) {
    return UserProfileLoaded(profiles ?? this.profiles);
  }
}

class UserProfileError extends UserProfileState {
  final String message;

  const UserProfileError(this.message);
}

class UserProfileOperationSuccess extends UserProfileState {
  final String message;
  final List<UserProfileEntity> profiles;

  const UserProfileOperationSuccess({
    required this.message,
    required this.profiles,
  });
}
```

#### 4.2 إنشاء Cubit

```dart
// lib/features/user_profile/presentation/cubit/user_profile_cubit.dart
import 'package:suadi_host/core/base/base_cubit.dart';
import 'package:suadi_host/core/base/use_case.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/usecases/usecases.dart';
import 'user_profile_state.dart';

class UserProfileCubit extends BaseCubit<UserProfileState> {
  UserProfileCubit({
    required GetAllUserProfilesUseCase getAllUserProfilesUseCase,
    required GetUserProfileByIdUseCase getUserProfileByIdUseCase,
    required CreateUserProfileUseCase createUserProfileUseCase,
    required UpdateUserProfileUseCase updateUserProfileUseCase,
    required DeleteUserProfileUseCase deleteUserProfileUseCase,
  })  : _getAllUserProfilesUseCase = getAllUserProfilesUseCase,
        _getUserProfileByIdUseCase = getUserProfileByIdUseCase,
        _createUserProfileUseCase = createUserProfileUseCase,
        _updateUserProfileUseCase = updateUserProfileUseCase,
        _deleteUserProfileUseCase = deleteUserProfileUseCase,
        super(const UserProfileInitial());

  final GetAllUserProfilesUseCase _getAllUserProfilesUseCase;
  final GetUserProfileByIdUseCase _getUserProfileByIdUseCase;
  final CreateUserProfileUseCase _createUserProfileUseCase;
  final UpdateUserProfileUseCase _updateUserProfileUseCase;
  final DeleteUserProfileUseCase _deleteUserProfileUseCase;

  List<UserProfileEntity> _profiles = [];

  Future<void> loadProfiles({bool forceRefresh = false}) async {
    safeEmit(const UserProfileLoading());

    final result = await _getAllUserProfilesUseCase(
      RefreshParams(forceRefresh: forceRefresh),
    );

    result.fold(
      (failure) {
        logger('Error loading profiles: ${failure.message}');
        safeEmit(UserProfileError(failure.message));
      },
      (profiles) {
        _profiles = profiles;
        safeEmit(UserProfileLoaded(profiles));
      },
    );
  }

  Future<void> createProfile(UserProfileEntity profile) async {
    safeEmit(const UserProfileLoading());

    final result = await _createUserProfileUseCase(
      CreateUserProfileParams(profile),
    );

    result.fold(
      (failure) => safeEmit(UserProfileError(failure.message)),
      (created) {
        _profiles = [..._profiles, created];
        safeEmit(UserProfileOperationSuccess(
          message: 'Profile created successfully',
          profiles: _profiles,
        ));
      },
    );
  }

  Future<void> updateProfile(UserProfileEntity profile) async {
    safeEmit(const UserProfileLoading());

    final result = await _updateUserProfileUseCase(
      UpdateUserProfileParams(profile),
    );

    result.fold(
      (failure) => safeEmit(UserProfileError(failure.message)),
      (updated) {
        _profiles = _profiles.map((p) => p.id == updated.id ? updated : p).toList();
        safeEmit(UserProfileOperationSuccess(
          message: 'Profile updated successfully',
          profiles: _profiles,
        ));
      },
    );
  }

  Future<void> deleteProfile(String id) async {
    safeEmit(const UserProfileLoading());

    final result = await _deleteUserProfileUseCase(IdParams(id));

    result.fold(
      (failure) => safeEmit(UserProfileError(failure.message)),
      (_) {
        _profiles = _profiles.where((p) => p.id != id).toList();
        safeEmit(UserProfileOperationSuccess(
          message: 'Profile deleted successfully',
          profiles: _profiles,
        ));
      },
    );
  }
}
```

#### 4.3 إنشاء Screen

```dart
// lib/features/user_profile/presentation/screens/user_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suadi_host/core/dependency_injection/service_locator.dart';
import '../cubit/user_profile_cubit.dart';
import '../cubit/user_profile_state.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserProfileCubit>()..loadProfiles(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Profiles'),
        ),
        body: BlocConsumer<UserProfileCubit, UserProfileState>(
          listener: (context, state) {
            if (state is UserProfileOperationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
            if (state is UserProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is UserProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is UserProfileError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    ElevatedButton(
                      onPressed: () {
                        context.read<UserProfileCubit>().loadProfiles(
                          forceRefresh: true,
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is UserProfileLoaded ||
                state is UserProfileOperationSuccess) {
              final profiles = state is UserProfileLoaded
                  ? state.profiles
                  : (state as UserProfileOperationSuccess).profiles;

              if (profiles.isEmpty) {
                return const Center(child: Text('No profiles found'));
              }

              return RefreshIndicator(
                onRefresh: () => context.read<UserProfileCubit>().loadProfiles(
                  forceRefresh: true,
                ),
                child: ListView.builder(
                  itemCount: profiles.length,
                  itemBuilder: (context, index) {
                    final profile = profiles[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: profile.avatarUrl != null
                            ? NetworkImage(profile.avatarUrl!)
                            : null,
                        child: profile.avatarUrl == null
                            ? Text(profile.firstName[0])
                            : null,
                      ),
                      title: Text(profile.fullName),
                      subtitle: Text(profile.email),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          context.read<UserProfileCubit>().deleteProfile(
                            profile.id,
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
```

### الخطوة 5: Dependency Injection

```dart
// lib/features/user_profile/di/user_profile_di.dart
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:suadi_host/core/api/dio_consumer/dio_consumer.dart';
import '../data/datasources/user_profile_remote_datasource.dart';
import '../data/mappers/user_profile_mapper.dart';
import '../data/models/user_profile_model.dart';
import '../data/repositories/user_profile_repository_impl.dart';
import '../domain/repositories/i_user_profile_repository.dart';
import '../domain/usecases/usecases.dart';
import '../presentation/cubit/user_profile_cubit.dart';

class UserProfileDI {
  UserProfileDI._();

  static final GetIt _sl = GetIt.instance;

  static void register() {
    _registerMappers();
    _registerDataSources();
    _registerRepository();
    _registerUseCases();
    _registerCubits();
  }

  static void _registerMappers() {
    _sl.registerLazySingleton<UserProfileMapper>(UserProfileMapper.new);
  }

  static void _registerDataSources() {
    _sl.registerLazySingleton<UserProfileRemoteDataSource>(
      () => UserProfileRemoteDataSourceImpl(dioConsumer: _sl<DioConsumer>()),
    );
  }

  static void _registerRepository() {
    _sl.registerLazySingleton<IUserProfileRepository>(
      () => UserProfileRepositoryImpl(
        remoteDataSource: _sl<UserProfileRemoteDataSource>(),
        userProfileBox: _sl<Box<UserProfileModel>>(),
        mapper: _sl<UserProfileMapper>(),
      ),
    );
  }

  static void _registerUseCases() {
    _sl.registerLazySingleton<GetAllUserProfilesUseCase>(
      () => GetAllUserProfilesUseCase(_sl<IUserProfileRepository>()),
    );
    _sl.registerLazySingleton<GetUserProfileByIdUseCase>(
      () => GetUserProfileByIdUseCase(_sl<IUserProfileRepository>()),
    );
    _sl.registerLazySingleton<CreateUserProfileUseCase>(
      () => CreateUserProfileUseCase(_sl<IUserProfileRepository>()),
    );
    _sl.registerLazySingleton<UpdateUserProfileUseCase>(
      () => UpdateUserProfileUseCase(_sl<IUserProfileRepository>()),
    );
    _sl.registerLazySingleton<DeleteUserProfileUseCase>(
      () => DeleteUserProfileUseCase(_sl<IUserProfileRepository>()),
    );
  }

  static void _registerCubits() {
    _sl.registerFactory<UserProfileCubit>(
      () => UserProfileCubit(
        getAllUserProfilesUseCase: _sl<GetAllUserProfilesUseCase>(),
        getUserProfileByIdUseCase: _sl<GetUserProfileByIdUseCase>(),
        createUserProfileUseCase: _sl<CreateUserProfileUseCase>(),
        updateUserProfileUseCase: _sl<UpdateUserProfileUseCase>(),
        deleteUserProfileUseCase: _sl<DeleteUserProfileUseCase>(),
      ),
    );
  }
}
```

### الخطوة 6: التسجيل والتشغيل

1. **سجل Hive Box** في `core_di.dart` (إذا استخدمت Hive):
```dart
// في setupHiveBoxes()
Hive.registerAdapter(UserProfileModelAdapter());
final userProfileBox = await Hive.openBox<UserProfileModel>('userProfiles');
sl.registerSingleton<Box<UserProfileModel>>(userProfileBox);
```

2. **أضف الـ Endpoint**:
```dart
// lib/core/api/end_points.dart
static const String userProfiles = '$_api/user-profiles';
static String userProfileById(String id) => '$_api/user-profiles/$id';
```

3. **سجل الـ Feature**:
```dart
// lib/core/dependency_injection/service_locator.dart
UserProfileDI.register();
```

4. **أضف Route**:
```dart
// lib/core/routes/app_router.dart
GoRoute(
  path: '/user-profiles',
  name: 'userProfiles',
  builder: (context, state) => const UserProfileScreen(),
),
```

5. **شغل build_runner**:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## نصائح مهمة

1. **استخدم أداة Feature Generator** لتوفير الوقت
2. **اتبع تسمية متسقة**: `snake_case` لأسماء الملفات، `PascalCase` للـ Classes
3. **لا تنسى التسجيل** في service_locator
4. **اختبر الـ Feature** قبل الـ commit
5. **راجع ملف INJECTION.txt** المُنشأ من الأداة للتعليمات

---

## أنظر أيضاً

- [ARCHITECTURE.md](./ARCHITECTURE.md) - هندسة المشروع
- [CODE_PATTERNS.md](./CODE_PATTERNS.md) - أنماط الكود
- [tools/flutter_feature_generator/HOW_TO_USE.md](../tools/flutter_feature_generator/HOW_TO_USE.md) - أداة الإنشاء
