import 'package:get/get.dart';
import '../models/article.dart';
import '../models/news_category.dart';
import 'package:flutter_application_7/services/news_services.dart';

class NewsController extends GetxController {
  // Observable variables
  var isLoading = false.obs;
  var articles = <Article>[].obs;
  var favoriteArticles = <Article>[].obs;
  var errorMessage = ''.obs;

  // Category
  var selectedCategory = 'general'.obs;
  var categories = <NewsCategory>[].obs;

  // Search
  var searchQuery = ''.obs;
  var isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    initializeCategories();
    fetchTopHeadlines();
  }

  void initializeCategories() {
    categories.value = NewsCategory.getAllCategories();
  }

  // Pilih kategori
  void selectCategory(String category) {
    selectedCategory.value = category;
    fetchNewsByCategory(category);
  }

  Future<void> fetchTopHeadlines() async {
    try {
      isLoading(true);
      errorMessage('');

      List<Article> result;
      try {
        result = await NewsService.getTopHeadlines(country: 'us');
      } catch (e) {
        print('Top headlines failed, trying Indonesian news: $e');
        result = await NewsService.getIndonesianNews();
      }

      articles.assignAll(result);

      if (result.isEmpty) {
        errorMessage('No news is available at this time.');
      }
    } catch (e) {
      errorMessage(
        'Failed to load news: ${e.toString().replaceAll('Exception: ', '')}',
      );
      print('Error: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchNewsByCategory(String category) async {
    selectedCategory.value = category;

    try {
      isLoading(true);
      errorMessage('');

      List<Article> result;
      try {
        result = await NewsService.getNewsByCategory(category);
      } catch (e) {
        print('Category news failed, trying search: $e');
        // fallback ke search dengan kata kunci
        String searchTerm = _getCategorySearchTerm(category);
        result = await NewsService.searchNews(searchTerm);
      }

      articles.assignAll(result);

      if (result.isEmpty) {
        errorMessage('No news for this category $category');
      }
    } catch (e) {
      errorMessage(
        'Failed to load category news: ${e.toString().replaceAll('Exception: ', '')}',
      );
      print('Error: $e');
    } finally {
      isLoading(false);
    }
  }

  // Helper konversi kategori ke search term
  String _getCategorySearchTerm(String category) {
    switch (category) {
      case 'business':
        return 'business finance economy';
      case 'entertainment':
        return 'entertainment celebrity movies';
      case 'health':
        return 'health medical healthcare';
      case 'science':
        return 'science technology research';
      case 'sports':
        return 'sports football basketball';
      case 'technology':
        return 'technology tech innovation';
      default:
        return 'news general';
    }
  }

  // Search news
  Future<void> searchNews(String query) async {
    if (query.isEmpty) {
      fetchTopHeadlines();
      return;
    }

    try {
      isLoading(true);
      errorMessage('');
      searchQuery(query);

      List<Article> result = await NewsService.searchNews(query);
      articles.assignAll(result);

      if (result.isEmpty) {
        errorMessage('No results found for your search "$query"');
      }
    } catch (e) {
      errorMessage(
        'Failed to find news: ${e.toString().replaceAll('Exception: ', '')}',
      );
      print('Error: $e');
    } finally {
      isLoading(false);
    }
  }

  void toggleFavorite(Article article) {
    if (isFavorite(article)) {
      favoriteArticles.removeWhere((item) => item.url == article.url);
      Get.snackbar(
        'Favorit',
        'Removed from favorites',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
      );
    } else {
      favoriteArticles.add(article);
      Get.snackbar(
        'Favorit',
        'Added to favorites',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
      );
    }
  }

  bool isFavorite(Article article) {
    return favoriteArticles.any((item) => item.url == article.url);
  }

  // Refresh news
  void refreshNews() {
    if (searchQuery.value.isNotEmpty) {
      searchNews(searchQuery.value);
    } else if (selectedCategory.value != 'general') {
      fetchNewsByCategory(selectedCategory.value);
    } else {
      fetchTopHeadlines();
    }
  }

  // Clear search
  void clearSearch() {
    searchQuery('');
    isSearching(false);
    selectedCategory('general');
    fetchTopHeadlines();
  }
}
