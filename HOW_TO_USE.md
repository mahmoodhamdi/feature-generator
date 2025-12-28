# Flutter Feature Generator - دليل الاستخدام

## التثبيت

### الخطوة 1: تثبيت الأداة globally

```bash
cd tools/flutter_feature_generator
dart pub global activate --source path .
```

### الخطوة 2: إضافة المسار للـ PATH

**Windows (PowerShell كـ Administrator):**
```powershell
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Users\alash\AppData\Local\Pub\Cache\bin", "User")
```

**ثم أعد فتح Terminal**

---

## طرق التشغيل

### الطريقة 1: بعد إضافة PATH (الأفضل)
```bash
fgen <feature_name> [options]
```

### الطريقة 2: من مجلد المشروع
```bash
dart run tools/flutter_feature_generator/bin/fgen.dart <feature_name> [options]
```

### الطريقة 3: المسار الكامل
```bash
"C:\Users\alash\AppData\Local\Pub\Cache\bin\fgen.bat" <feature_name> [options]
```

---

## الأوامر الأساسية

### عرض المساعدة
```bash
fgen --help
fgen -h
```

### عرض الإصدار
```bash
fgen --version
fgen -v
```

### الوضع التفاعلي (Interactive Mode)
```bash
fgen --interactive
fgen -i
```

---

## إنشاء Feature جديد

### Feature بسيط
```bash
fgen user_profile
```

### Feature مع Pagination
```bash
fgen product --pagination
fgen product -p
```

### Feature مع Hive (Local Storage)
```bash
fgen order --hive
```

### Feature مع Freezed (Immutability)
```bash
fgen booking --freezed
fgen booking -f
```

### Feature مع كل الخيارات
```bash
fgen payment --pagination --hive --freezed
```

---

## خيارات إضافية

### بدون ملفات Tests
```bash
fgen user --no-tests
```

### بدون CRUD UseCases
```bash
fgen settings --no-crud
```

### معاينة بدون إنشاء (Dry Run)
```bash
fgen test_feature --dry-run
```

### الكتابة فوق ملفات موجودة
```bash
fgen existing_feature --force
```

### تحديد مسار المشروع
```bash
fgen user --path "C:\path\to\project"
```

---

## صيغ اسم الـ Feature

كل هذه الصيغ متكافئة:

| الصيغة | المثال |
|--------|--------|
| snake_case | `user_profile` |
| PascalCase | `UserProfile` |
| kebab-case | `user-profile` |
| مع مسافات | `"user profile"` |

```bash
# كلها تنتج نفس النتيجة:
fgen user_profile
fgen UserProfile
fgen user-profile
fgen "user profile"
```

---

## الهيكل المُنشأ

```
lib/features/<feature_name>/
├── data/
│   ├── datasources/
│   │   └── <feature>_remote_datasource.dart
│   ├── models/
│   │   └── <feature>_model.dart
│   ├── mappers/
│   │   └── <feature>_mapper.dart
│   └── repositories/
│       └── <feature>_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── <feature>_entity.dart
│   ├── repositories/
│   │   └── i_<feature>_repository.dart
│   └── usecases/
│       ├── get_all_<feature>s_usecase.dart
│       ├── get_<feature>_by_id_usecase.dart
│       ├── create_<feature>_usecase.dart
│       ├── update_<feature>_usecase.dart
│       ├── delete_<feature>_usecase.dart
│       └── usecases.dart
├── presentation/
│   ├── cubit/
│   │   ├── <feature>_cubit.dart
│   │   └── <feature>_state.dart
│   ├── screens/
│   │   └── <feature>_screen.dart
│   └── widgets/
│       └── <feature>_appbar_widget.dart
└── di/
    ├── <feature>_di.dart
    └── INJECTION.txt
```

---

## أمثلة عملية

### 1. إنشاء Feature للمستخدمين
```bash
fgen user --pagination
```

### 2. إنشاء Feature للمنتجات مع Caching
```bash
fgen product --pagination --hive
```

### 3. إنشاء Feature للحجوزات مع Freezed
```bash
fgen booking --freezed --pagination
```

### 4. معاينة Feature قبل الإنشاء
```bash
fgen payment --dry-run
```

### 5. الوضع التفاعلي (يسألك عن كل خيار)
```bash
fgen -i
```

---

## الخطوات بعد الإنشاء

1. **راجع ملف `INJECTION.txt`** في مجلد `di/` للتعليمات

2. **أضف Endpoint** في `lib/core/api/end_points.dart`:
   ```dart
   static const String users = '/users';
   ```

3. **سجل الـ Feature** في `lib/core/dependency_injection/service_locator.dart`:
   ```dart
   import 'package:suadi_host/features/user/di/user_di.dart';

   // في setupDependencies():
   setupUserDI();
   ```

4. **أضف Route** في `lib/core/routes/app_router.dart`:
   ```dart
   GoRoute(
     path: '/users',
     builder: (context, state) => const UserScreen(),
   ),
   ```

5. **إذا استخدمت Freezed**, شغل:
   ```bash
   flutter pub run build_runner build
   ```

---

## استكشاف الأخطاء

### الأداة غير موجودة
```bash
# تأكد من إضافة المسار للـ PATH:
echo $env:Path  # PowerShell
# أو استخدم المسار الكامل
```

### Feature موجود مسبقاً
```bash
# استخدم --force للكتابة فوقه:
fgen existing_feature --force
```

### ليس مشروع Flutter
```bash
# تأكد أنك في مجلد مشروع Flutter
# أو حدد المسار:
fgen feature --path "C:\path\to\flutter\project"
```

---

## المساعدة السريعة

```bash
# كل الخيارات
fgen --help

# إصدار الأداة
fgen --version

# وضع تفاعلي
fgen -i
```
