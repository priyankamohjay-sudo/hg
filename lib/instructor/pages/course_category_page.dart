import 'package:flutter/material.dart';
import 'dart:math' show min;
import '../services/categories_service.dart';

// Removed local CourseCategory mock model; using API model CategoryWithCount

class CourseCategoryPage extends StatefulWidget {
  const CourseCategoryPage({super.key});

  @override
  State<CourseCategoryPage> createState() => _CourseCategoryPageState();
}

class _CourseCategoryPageState extends State<CourseCategoryPage> {
  final CategoriesService _categoriesService = CategoriesService();
  List<CategoryWithCount> _apiCategories = [];
  List<CategoryWithCount> _filteredApiCategories = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _searchQuery = '';

  Future<void> _fetchCategoriesWithCounts() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final categories = await _categoriesService.getCategoriesWithCounts();

      setState(() {
        _apiCategories = categories;
        _filteredApiCategories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load categories: $e';
      });
      print('Error loading categories: $e');
    }
  }

  void _filterByName(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredApiCategories = _apiCategories;
      } else {
        final q = query.toLowerCase();
        _filteredApiCategories = _apiCategories
            .where((c) => c.name.toLowerCase().contains(q))
            .toList();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchCategoriesWithCounts();
  }

  // Removed mock filtering; using API list filtering

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Category'),
        backgroundColor: const Color(0xFF5F299E),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  final controller = TextEditingController(text: _searchQuery);
                  return AlertDialog(
                    title: const Text('Search Categories'),
                    content: TextField(
                      controller: controller,
                      autofocus: true,
                      onChanged: _filterByName,
                      decoration: const InputDecoration(
                        hintText: 'Enter category name...',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          controller.clear();
                          _filterByName('');
                          Navigator.pop(context);
                        },
                        child: const Text('Clear'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchCategoriesWithCounts,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with count
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'You have total ${_apiCategories.length} Categories',
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                      const SizedBox.shrink(),
                    ],
                  ),
                ),

                // API Categories Section (if available)
                if (_apiCategories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Categories from API',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _fetchCategoriesWithCounts,
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Refresh'),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color(0xFF5F299E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _apiCategories.length,
                            itemBuilder: (context, index) {
                              final category = _apiCategories[index];
                              return Card(
                                elevation: 4,
                                margin: const EdgeInsets.only(
                                  right: 16,
                                  bottom: 8,
                                ),
                                child: Container(
                                  width: 180,
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor:
                                                Colors.primaries[index %
                                                    Colors.primaries.length],
                                            child: Text(
                                              category.name.substring(0, 1),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              category.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          const Icon(Icons.book, size: 16),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Courses: ${category.courseCount}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'ID: ${category.id.substring(0, min(8, category.id.length))}...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                // Categories Grid (API)
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: _filteredApiCategories.length,
                    itemBuilder: (context, index) {
                      final category = _filteredApiCategories[index];
                      return _buildApiCategoryCard(category);
                    },
                  ),
                ),
              ],
            ),
      // Removed FAB that added mock categories
    );
  }

  Widget _buildApiCategoryCard(CategoryWithCount category) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                        Colors.primaries[category.name.hashCode %
                            Colors.primaries.length],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      category.name.isNotEmpty
                          ? category.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox.shrink(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              category.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Courses: ${category.courseCount}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            if ((category.description ?? '').isNotEmpty)
              Expanded(
                child: Text(
                  category.description!,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
