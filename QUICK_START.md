# Quick Start Guide

Get your first feature generated in 5 minutes!

---

## Step 1: Install the Tool

```bash
cd tools/flutter_feature_generator
dart pub get
dart pub global activate --source path .
```

**Verify installation:**
```bash
fgen --version
# Output: Flutter Feature Generator v1.0.0
```

---

## Step 2: Navigate to Your Project

```bash
cd /path/to/your/flutter/project
```

Make sure you're in the directory containing `pubspec.yaml`.

---

## Step 3: Generate Your First Feature

```bash
fgen product
```

**Output:**
```
╔═══════════════════════════════════════════════════════════════╗
║  Flutter Feature Generator v1.0.0                             ║
║  Clean Architecture Feature Scaffolding Tool                  ║
╚═══════════════════════════════════════════════════════════════╝

  → Validating project...
  ✓ Valid Flutter project
  Package           : your_app_name

  ┌─ Configuration ───────────────────────────────────────────┐
  │ Feature          product                                  │
  │ Package          your_app_name                            │
  │ Freezed          No                                       │
  │ Tests            Yes                                      │
  │ Pagination       No                                       │
  │ Hive Storage     No                                       │
  │ CRUD UseCases    Yes                                      │
  └───────────────────────────────────────────────────────────┘

  ═══ Generating Product Feature ═════════════════════════════

  ─── Domain Layer ───────────────────────────────────────────
  ✓ Entity
  ✓ Repository Interface
  ✓ GetAll UseCase
  ✓ GetById UseCase
  ✓ Create UseCase
  ✓ Update UseCase
  ✓ Delete UseCase
  ✓ UseCases Barrel

  ─── Data Layer ─────────────────────────────────────────────
  ✓ Model
  ✓ Mapper
  ✓ Remote DataSource
  ✓ Repository Implementation

  ─── Presentation Layer ─────────────────────────────────────
  ✓ State
  ✓ Cubit
  ✓ Screen
  ✓ AppBar Widget

  ─── Dependency Injection ───────────────────────────────────
  ✓ DI Setup
  ✓ Injection Instructions

  ═══ Generation Results ═════════════════════════════════════

  Files created     : 17
  Duration          : 45ms

  ✨ Feature "Product" generated successfully!

  ℹ Next steps:
  1. Review INJECTION.txt for DI setup instructions
  2. Add endpoint to EndPoints class
  3. Register feature in service_locator.dart
  4. Add route to app_router.dart
```

---

## Step 4: Follow the INJECTION.txt Instructions

Open `lib/features/product/INJECTION.txt` and follow the steps:

### 4.1 Add Import

```dart
// In service_locator.dart
import 'package:your_app/features/product/di/product_di.dart';
```

### 4.2 Register DI

```dart
// In initializeServiceLocator()
setupProductDI();
```

### 4.3 Add Endpoint

```dart
// In end_points.dart
static const String products = '$baseUrl/products';
```

### 4.4 Add Route

```dart
// In app_router.dart
GoRoute(
  path: '/product',
  name: 'product',
  builder: (context, state) => const ProductScreen(),
),
```

---

## Step 5: Customize Your Entity

Open `lib/features/product/domain/entities/product_entity.dart`:

```dart
class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;           // Add your fields
  final String imageUrl;        // Add your fields
  final int stock;              // Add your fields
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Update constructor and copyWith accordingly
}
```

Don't forget to update the corresponding:
- `product_model.dart` (with JSON keys)
- `product_mapper.dart` (mapping logic)

---

## Step 6: Run Your App

```bash
flutter run
```

Navigate to your new feature:
```dart
context.go('/product');
```

---

## Common Use Cases

### Feature with Pagination

```bash
fgen post --pagination
```

Great for: feeds, lists with infinite scroll

### Feature with Local Caching (Hive)

```bash
fgen cart --hive
```

Great for: offline-first features, shopping carts

### Feature with Freezed Immutability

```bash
fgen user --freezed
```

Great for: type-safe data classes, complex states

### Full-Featured Generation

```bash
fgen order --pagination --hive --freezed
```

### Interactive Mode

Don't remember all the flags? Use interactive mode:

```bash
fgen -i
```

---

## Tips

1. **Name Convention**: Use singular form (e.g., `product`, not `products`)

2. **Check Dry Run First**: Preview what will be created:
   ```bash
   fgen product --dry-run
   ```

3. **Force Regeneration**: Overwrite existing feature:
   ```bash
   fgen product --force
   ```

4. **Skip Tests**: For quick prototyping:
   ```bash
   fgen product --no-tests
   ```

---

## Need Help?

```bash
fgen --help
```

Or check the full [README.md](./README.md) for detailed documentation.
