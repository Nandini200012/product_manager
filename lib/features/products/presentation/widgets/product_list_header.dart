import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/product_category.dart';

class ProductListHeader extends StatelessWidget {
  const ProductListHeader({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onCategorySelected,
  });

  final TextEditingController searchController;
  final List<ProductCategory> categories;
  final String? selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            onSubmitted: onSearchSubmitted,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final isAllSelected = selectedCategory == null;
                    return ChoiceChip(
                      label: Text(
                        'All',
                        style: TextStyle(
                          color: isAllSelected
                              ? Colors.white
                              : AppTheme.inkPrimary,
                        ),
                      ),
                      selected: isAllSelected,
                      onSelected: (_) => onCategorySelected(null),
                    );
                  }
                  final category = categories[index - 1];
                  final isSelected = selectedCategory == category.slug;
                  return ChoiceChip(
                    label: Text(
                      category.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.inkPrimary,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) =>
                        onCategorySelected(isSelected ? null : category.slug),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
