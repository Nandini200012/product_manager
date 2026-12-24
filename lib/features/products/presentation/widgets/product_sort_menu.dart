import 'package:flutter/material.dart';

import '../../data/datasources/product_remote_data_source.dart';

class ProductSortMenu extends StatelessWidget {
  const ProductSortMenu({
    super.key,
    required this.selectedSort,
    required this.onSelected,
  });

  final ProductSortOption selectedSort;
  final ValueChanged<ProductSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ProductSortOption>(
      tooltip: 'Sort products',
      icon: const Icon(Icons.sort_rounded),
      initialValue: selectedSort,
      onSelected: onSelected,
      itemBuilder: (context) => ProductSortOption.values
          .map(
            (option) => PopupMenuItem<ProductSortOption>(
              value: option,
              child: Row(
                children: [
                  Expanded(child: Text(option.label)),
                  if (option == selectedSort)
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
