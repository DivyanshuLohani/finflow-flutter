import 'dart:ui';

import 'package:drift/drift.dart' as drift; // Note: Renamed to avoid name clash
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../database/dao/daos.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category/category_item.dart';

// --- ADD THIS HELPER EXTENSION ---
// Helper to convert Color <-> Hex String
extension ColorHex on Color {
  /// Prefixes a hash sign if missing and converts to uppercase.
  String toHex() {
    return '#${value.toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Parses a hex string into a Color.
  static Color fromHex(String hex) {
    String formattedHex = hex.toUpperCase().replaceAll("#", "");
    if (formattedHex.length == 6) {
      formattedHex = "FF$formattedHex";
    }
    return Color(int.parse(formattedHex, radix: 16));
  }
}
// ---------------------------------

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late CategoryDao categoryDao;

  @override
  void initState() {
    super.initState();
    categoryDao = context.read<CategoryDao>();
  }

  Color _parseColor(String hex) {
    String formattedHex = hex.toUpperCase().replaceAll("#", "");
    if (formattedHex.length == 6) {
      formattedHex = "FF$formattedHex";
    }
    return Color(int.parse(formattedHex, radix: 16));
  }

  void _showCategoryDialog({CategoryData? category}) {
    // UPDATED to use showModalBottomSheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // IMPORTANT for keyboard
      backgroundColor: Colors.transparent, // Use blur effect
      builder: (_) =>
          CategoryDialog(categoryDao: categoryDao, category: category),
    );
  }

  void _showDeleteConfirmation(CategoryData category) {
    // Show a confirmation dialog before deleting
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1E27), // Match your dialog style
        title: const Text("Delete Category?"),
        content: Text(
          "Are you sure you want to delete '${category.name}'? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            child: Text("Cancel", style: TextStyle(color: Colors.white70)),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: Text("Delete", style: TextStyle(color: Colors.red.shade400)),
            onPressed: () {
              categoryDao.deleteCategory(category.id);
              Navigator.pop(ctx); // Close the dialog
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${category.name} deleted")),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- DUMMY DATA HELPERS ---
  // This map provides dummy icons based on category names
  final Map<String, IconData> _dummyIconMap = {
    "food": Icons.fastfood_outlined,
    "transport": Icons.directions_bus_outlined,
    "shopping": Icons.shopping_bag_outlined,
    "utilities": Icons.lightbulb_outline,
    "health": Icons.medical_services_outlined,
    "rent": Icons.house_outlined,
    "entertainment": Icons.movie_outlined,
    "education": Icons.school_outlined,
  };

  IconData _getDummyIcon(String name) {
    for (var key in _dummyIconMap.keys) {
      if (name.toLowerCase().contains(key)) {
        return _dummyIconMap[key]!;
      }
    }
    return Icons.category_outlined; // Default icon
  }
  // --- END DUMMY DATA ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text("Categories", style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showCategoryDialog(),
          ),
        ],
      ),
      body: StreamBuilder<List<CategoryData>>(
        stream: categoryDao.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 72,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No categories found",
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.65),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Add a new category using the '+' button.",
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          // Use GridView.builder instead of ListView
          return GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 columns
              crossAxisSpacing: 12, // Horizontal spacing
              mainAxisSpacing: 12, // Vertical spacing
              childAspectRatio: 0.85, // Tiles are slightly taller than wide
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final color = _parseColor(category.color);

              // --- DUMMY DATA GENERATION ---
              // Generate dummy spending data based on category name/index
              final dummyBudget = (category.name.length * 90.0) + 200.0;
              final dummySpent =
                  (dummyBudget * (category.id.hashCode % 100) / 100.0).clamp(
                    20.0,
                    dummyBudget,
                  );
              final icon = _getDummyIcon(category.name);
              // --- END DUMMY DATA ---

              return CategoryGridTile(
                name: category.name,
                amountSpent: dummySpent,
                budget: dummyBudget,
                icon: icon,
                color: color,
                onTap: () => _showCategoryDialog(category: category),
                onLongPress: () => _showDeleteConfirmation(category),
              );
            },
          );
        },
      ),
    );
  }
}

// --- The Dialog Widget (Unchanged) ---
// (Paste the _CategoryDialog widget code from the previous response here)
class CategoryDialog extends StatefulWidget {
  final CategoryDao categoryDao;
  final CategoryData? category;

  const CategoryDialog({super.key, required this.categoryDao, this.category});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final TextEditingController nameController = TextEditingController();
  bool get isEditing => widget.category != null;

  // --- ADDED FOR COLOR PICKER ---
  late Color selectedColor;

  // Define a list of colors to pick from
  final List<Color> _predefinedColors = [
    ColorHex.fromHex("#FF5733"), // Red
    ColorHex.fromHex("#FFC300"), // Yellow
    ColorHex.fromHex("#DAF7A6"), // Light Green
    ColorHex.fromHex("#33FF57"), // Bright Green
    ColorHex.fromHex("#33B5FF"), // Blue
    ColorHex.fromHex("#581845"), // Purple
    ColorHex.fromHex("#C70039"), // Dark Red
    ColorHex.fromHex("#FF33A1"), // Pink
    ColorHex.fromHex("#33FFF6"), // Cyan
    ColorHex.fromHex("#F3FF33"), // Lemon
    ColorHex.fromHex("#FF8F33"), // Orange
    ColorHex.fromHex("#B533FF"), // Lavender
  ];
  // ------------------------------

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      nameController.text = widget.category!.name;
      selectedColor = ColorHex.fromHex(
        widget.category!.color,
      ); // Set existing color
    } else {
      selectedColor = _predefinedColors[0]; // Set default color
    }
  }

  Future<void> _saveCategory() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Name cannot be empty")));
      return;
    }

    final companion = CategoryCompanion(
      id: isEditing
          ? drift.Value(widget.category!.id)
          : drift.Value(const Uuid().v4()),
      name: drift.Value(name),
      userId: isEditing
          ? drift.Value(widget.category!.userId)
          : const drift.Value("local_user"),
      updatedAt: drift.Value(DateTime.now()),
      isSynced: const drift.Value(false),
      // --- UPDATED TO SAVE COLOR ---
      color: drift.Value(selectedColor.toHex()),
      // -----------------------------
    );

    await widget.categoryDao.upsertCategory(companion);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 22,
            left: 22,
            right: 22,
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, // Align text left
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  // Center the title
                  child: Text(isEditing ? "Edit Category" : "New Category"),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Category Name",
                    hintStyle: const TextStyle(color: Colors.white30),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 24),

                // --- ADDED COLOR PICKER UI ---
                const Text(
                  "Color",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12, // Horizontal spacing
                  runSpacing: 12, // Vertical spacing
                  children: _predefinedColors.map((color) {
                    final bool isSelected = color.value == selectedColor.value;
                    return GestureDetector(
                      onTap: () {
                        setState(() => selectedColor = color);
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 2.5)
                              : null,
                        ),
                        // Show a checkmark on the selected color
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),

                // -----------------------------
                const SizedBox(height: 24), // Increased spacing
                GestureDetector(
                  onTap: _saveCategory,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
