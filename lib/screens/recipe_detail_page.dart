import 'package:flutter/material.dart';
import '../models/saved_recipe.dart';
import '../theme/app_colors.dart';

class RecipeDetailPage extends StatelessWidget {
  final SavedRecipe recipe;
  final VoidCallback onBack;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: AppColors.recipeDetail,
          borderRadius: BorderRadius.circular(8),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tombol kembali
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // Gambar resep
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: double.infinity,
                        height: 200,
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

                    const SizedBox(height: 16),

                    // Nama resep
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            recipe.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.bookmark,
                          color: Colors.white,
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Kategori
                    Text(
                      recipe.mealCategory,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Deskripsi
                    const Text(
                      'Description',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      recipe.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}