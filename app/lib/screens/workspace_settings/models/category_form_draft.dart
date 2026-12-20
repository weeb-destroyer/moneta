import 'package:domain_shared/domain_shared.dart';

/// Preset `#RRGGBB` hex colors offered when customizing a category's indicator dot.
const List<String> presetCategoryColors = [
  '#E11D48',
  '#EA580C',
  '#D97706',
  '#059669',
  '#0D9488',
  '#0284C7',
  '#4F46E5',
  '#7C3AED',
  '#DB2777',
  '#64748B',
];

/// Operating mode for the category form dialog.
enum CategoryFormMode {
  /// Creates a new root category or subcategory.
  create,

  /// Edits an existing category or subcategory.
  edit,
}

/// Editable draft representing category form inputs and their validation rules.
class CategoryFormDraft {
  /// Creates a category form draft with [ledgerId], [name], [type], optional [parentId], and optional [color].
  const CategoryFormDraft({required this.ledgerId, required this.name, required this.type, this.parentId, this.color});

  /// Maximum allowed character count for a category name after trimming.
  static const int maxNameLength = 100;

  /// Owning ledger identifier selected for this category.
  final String ledgerId;

  /// Raw category name entered by the user.
  final String name;

  /// Selected transaction direction for this category.
  final CategoryType type;

  /// Optional parent category identifier when creating or editing a subcategory.
  final String? parentId;

  /// Optional `#RRGGBB` color string chosen by the user (`null` uses the type default color).
  final String? color;

  /// Trimmed category name ready for persistence.
  String get normalizedName => name.trim();

  /// Trimmed, uppercased hex color string, or `null` when empty.
  String? get normalizedColor {
    final trimmed = color?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.toUpperCase();
  }

  /// Whether [normalizedName] is empty.
  bool get isNameEmpty => normalizedName.isEmpty;

  /// Whether [normalizedName] exceeds [maxNameLength].
  bool get isNameTooLong => normalizedName.length > maxNameLength;

  /// Whether the draft satisfies all client-side category validation rules.
  bool get isValid => ledgerId.trim().isNotEmpty && !isNameEmpty && !isNameTooLong;
}

/// Validated submission result returned when the user confirms the category form dialog.
class CategoryFormResult {
  /// Creates a validated category form result.
  const CategoryFormResult({required this.ledgerId, required this.name, required this.type, this.parentId, this.color});

  /// Owning ledger identifier.
  final String ledgerId;

  /// Trimmed category name.
  final String name;

  /// Selected transaction direction for this category.
  final CategoryType type;

  /// Optional parent category identifier (`null` for root categories).
  final String? parentId;

  /// Optional normalized `#RRGGBB` color string (`null` for the default semantic color).
  final String? color;
}
