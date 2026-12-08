import 'package:flutter/material.dart';
import '../models/saved_recipe.dart';
import '../theme/app_colors.dart';

class SavedRecipeCard extends StatefulWidget {
  final SavedRecipe recipe;
  final VoidCallback onFavorite;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SavedRecipeCard({
    super.key,
    required this.recipe,
    required this.onFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<SavedRecipeCard> createState() =>
      _SavedRecipeCardState();
}

class _SavedRecipeCardState extends State<SavedRecipeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return MouseRegion(
      cursor: SystemMouseCursors.click,

      onEnter: (_) {
        setState(() => _isHovered = true);
      },

      onExit: (_) {
        setState(() => _isHovered = false);
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),

        decoration: BoxDecoration(
          color: _isHovered
              ? AppColors.recipeCardHover
              : AppColors.recipeCard,
          borderRadius: BorderRadius.circular(8),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar resep
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  width: double.infinity,
                  color: AppColors.background,

                  child: recipe.imageUrl.isEmpty
                      ? const Icon(Icons.image_outlined)
                      : Image.network(
                          recipe.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Nama resep dan tombol love
            Row(
              children: [
                Expanded(
                  child: Text(
                    recipe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: widget.onFavorite,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  icon: Icon(
                    recipe.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: recipe.isFavorite
                        ? AppColors.favorite
                        : Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),

            // Kategori
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                recipe.mealCategory,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.recipeCardHover,
                  fontSize: 10,
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Deskripsi
            Text(
              recipe.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 4),

            // Tombol Edit dan Delete
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: widget.onEdit,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.recipeCardHover,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                Expanded(
                  child: TextButton(
                    onPressed: widget.onDelete,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary1,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Delete',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SavedRecipeImage extends StatelessWidget {
  final String imageUrl;

  const SavedRecipeImage(
    this.imageUrl, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      child: imageUrl.isEmpty
          ? const Icon(Icons.image_outlined)
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) {
                return const Icon(Icons.broken_image);
              },
            ),
    );
  }
}