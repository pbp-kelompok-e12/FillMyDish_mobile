import '../models/saved_recipe.dart';
import 'api_client.dart';
import 'auth_state.dart';

class SavedRecipeService {
  SavedRecipeService(this.auth);

  final AuthState auth;

  static const _path = '/api/saved-recipes/';

  String get _token =>
      auth.token ?? (throw const ApiException(401, ''));

  // Mengambil daftar resep
  Future<List<SavedRecipe>> list() async {
    final data = await auth.apiClient.requestJson(
      'GET',
      _path,
      token: _token,
    );

    return (data as List)
        .map((item) =>
            SavedRecipe.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Mengambil detail resep
  Future<SavedRecipe> detail(int id) async {
    return SavedRecipe.fromJson(
      await auth.apiClient.requestJson(
        'GET',
        '$_path$id/',
        token: _token,
      ),
    );
  }

  // Menyimpan resep dari Recipe Finder
  Future<void> saveFromFinder(int recipeId) async {
    await auth.apiClient.requestJson(
      'POST',
      _path,
      token: _token,
      body: {'recipe_id': recipeId},
    );
  }

  // Mengubah favorite atau kategori
  Future<SavedRecipe> update(
    int id,
    Map<String, Object> changes,
  ) async {
    return SavedRecipe.fromJson(
      await auth.apiClient.requestJson(
        'PATCH',
        '$_path$id/',
        token: _token,
        body: changes,
      ),
    );
  }

  // Menghapus resep
  Future<void> delete(int id) async {
    await auth.apiClient.requestJson(
      'DELETE',
      '$_path$id/',
      token: _token,
    );
  }

  // Menangani pesan error
  static String errorMessage(Object error) {
    if (error is NetworkException) {
      return error.message;
    }

    if (error is ApiException) {
      if (error.statusCode == 401 ||
          error.statusCode == 403) {
        return 'Please sign in again.';
      }

      if (error.statusCode == 404) {
        return 'This recipe is no longer available.';
      }

      if (error.statusCode == 409) {
        return 'Remove this recipe from your meal plans before deleting it.';
      }
    }

    return 'Could not complete the request. Please try again.';
  }
}