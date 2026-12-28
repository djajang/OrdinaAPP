import 'package:material_ui/material_ui.dart';
import '../theme/ordina_theme.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isIncome,
    this.isExtra = false,
  });

  final String id;
  final String name;
  final String iconKey;
  final bool isIncome;
  final bool isExtra;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'isIncome': isIncome,
        'isExtra': isExtra,
      };

  factory CategoryItem.fromJson(Map<String, dynamic> json) => CategoryItem(
        id: json['id'] as String? ?? 'other',
        name: json['name'] as String? ?? 'Lainnya',
        iconKey: json['iconKey'] as String? ?? 'category',
        isIncome: json['isIncome'] as bool? ?? false,
        isExtra: json['isExtra'] as bool? ?? false,
      );
}

class CategoryCatalog {
  CategoryCatalog._();

  static const List<CategoryItem> defaultExpenseCategories = [
    CategoryItem(id: 'makan', name: 'Makan', iconKey: 'restaurant', isIncome: false),
    CategoryItem(id: 'transport', name: 'Transport', iconKey: 'directions_car', isIncome: false),
    CategoryItem(id: 'belanja', name: 'Belanja', iconKey: 'shopping_bag', isIncome: false),
    CategoryItem(id: 'tagihan', name: 'Tagihan', iconKey: 'receipt_long', isIncome: false),
    CategoryItem(id: 'hiburan', name: 'Hiburan', iconKey: 'local_cafe', isIncome: false),
  ];

  static const List<CategoryItem> extraExpenseCategories = [
    CategoryItem(id: 'kesehatan', name: 'Kesehatan', iconKey: 'medical_services', isIncome: false, isExtra: true),
    CategoryItem(id: 'pendidikan', name: 'Pendidikan', iconKey: 'school', isIncome: false, isExtra: true),
    CategoryItem(id: 'donasi', name: 'Donasi', iconKey: 'volunteer_activism', isIncome: false, isExtra: true),
    CategoryItem(id: 'perawatan', name: 'Perawatan', iconKey: 'spa', isIncome: false, isExtra: true),
    CategoryItem(id: 'olahraga', name: 'Olahraga', iconKey: 'fitness_center', isIncome: false, isExtra: true),
    CategoryItem(id: 'keluarga', name: 'Keluarga', iconKey: 'family_restroom', isIncome: false, isExtra: true),
  ];

  static const List<CategoryItem> defaultIncomeCategories = [
    CategoryItem(id: 'gaji', name: 'Gaji', iconKey: 'payments', isIncome: true),
    CategoryItem(id: 'freelance', name: 'Freelance', iconKey: 'work', isIncome: true),
    CategoryItem(id: 'bonus', name: 'Bonus', iconKey: 'stars', isIncome: true),
    CategoryItem(id: 'investasi', name: 'Investasi', iconKey: 'trending_up', isIncome: true),
    CategoryItem(id: 'hadiah', name: 'Hadiah', iconKey: 'redeem', isIncome: true),
  ];

  static const List<String> customIconKeys = [
    'category',
    'label',
    'payments',
    'shopping_bag',
    'favorite',
    'star',
  ];

  static IconData iconForKey(String key) {
    switch (key) {
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      case 'receipt_long':
        return Icons.receipt_long_outlined;
      case 'local_cafe':
        return Icons.local_cafe_outlined;
      case 'medical_services':
        return Icons.medical_services_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'volunteer_activism':
        return Icons.volunteer_activism_outlined;
      case 'spa':
        return Icons.spa_outlined;
      case 'fitness_center':
        return Icons.fitness_center_outlined;
      case 'family_restroom':
        return Icons.family_restroom_outlined;
      case 'payments':
        return Icons.payments_outlined;
      case 'work':
        return Icons.work_outline;
      case 'stars':
        return Icons.stars_outlined;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'redeem':
        return Icons.redeem_outlined;
      case 'swap_horiz':
        return Icons.swap_horiz_rounded;
      case 'label':
        return Icons.label_outline;
      case 'favorite':
        return Icons.favorite_outline;
      case 'star':
        return Icons.star_outline;
      case 'bolt':
        return Icons.bolt_outlined;
      case 'directions_run':
        return Icons.directions_run_rounded;
      default:
        return Icons.category_outlined;
    }
  }

  static (Color bg, Color fg) colorsForCategory(String categoryId, {bool isIncome = false, bool isTransfer = false}) {
    if (isTransfer) {
      return (OrdinaColors.primaryTint, OrdinaColors.primary);
    }
    if (isIncome) {
      return (OrdinaColors.secondaryTint, OrdinaColors.secondary);
    }
    switch (categoryId) {
      case 'makan':
        return (OrdinaColors.primaryTint, OrdinaColors.primary);
      case 'transport':
        return (OrdinaColors.tertiaryTint, OrdinaColors.tertiary);
      case 'tagihan':
        return (OrdinaColors.errorContainer, OrdinaColors.onErrorContainer);
      case 'belanja':
        return (OrdinaColors.surfaceContainerLow, OrdinaColors.onSurface);
      case 'hiburan':
      case 'olahraga':
      case 'kesehatan':
        return (OrdinaColors.secondaryTint, OrdinaColors.secondary);
      default:
        return (OrdinaColors.primaryTint, OrdinaColors.primary);
    }
  }
}
