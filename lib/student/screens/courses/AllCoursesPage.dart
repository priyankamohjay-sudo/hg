import 'package:flutter/material.dart';
import 'CourseDetailsPage.dart';

class AllCoursesPage extends StatefulWidget {
  final String selectedLanguage;

  const AllCoursesPage({super.key, required this.selectedLanguage});

  @override
  State<AllCoursesPage> createState() => _AllCoursesPageState();
}

class _AllCoursesPageState extends State<AllCoursesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Filter variables
  double _minRating = 0.0;
  double _maxPrice = 200.0;

  // Sample course data with ratings and prices
  final List<Map<String, dynamic>> courses = [
    {
      'title': 'Flutter Development Fundamentals',
      'author': 'By John Carter',
      'image': 'assets/images/developer.png',
      'rating': 4.8,
      'price': 59.99,
      'accessDays': 80,
    },
    {
      'title': 'User Experience Design Fundamentals',
      'author': 'By John Carter',
      'image': 'assets/images/tester.jpg',
      'rating': 4.6,
      'price': 79.99,
      'accessDays': 80,
    },
    {
      'title': 'DevOps and Cloud Computing',
      'author': 'By John Carter',
      'image': 'assets/images/devop.jpg',
      'rating': 4.7,
      'price': 89.99,
      'accessDays': 90,
    },
    {
      'title': 'Software Testing and QA',
      'author': 'By John Carter',
      'image': 'assets/images/test.png',
      'rating': 4.5,
      'price': 69.99,
      'accessDays': 75,
    },
    {
      'title': 'Complete Flutter Development',
      'author': 'By Sarah Wilson',
      'image': 'assets/images/developer.png',
      'rating': 4.9,
      'price': 99.99,
      'accessDays': 120,
    },
    {
      'title': 'Digital Marketing Mastery',
      'author': 'By Mike Johnson',
      'image': 'assets/images/splash1.png',
      'rating': 4.4,
      'price': 49.99,
      'accessDays': 60,
    },
    {
      'title': 'Python for Data Science',
      'author': 'By Dr. Emily Chen',
      'image': 'assets/images/devop.jpg',
      'rating': 4.8,
      'price': 84.99,
      'accessDays': 100,
    },
    {
      'title': 'Web Design Fundamentals',
      'author': 'By Alex Rodriguez',
      'image': 'assets/images/homescreen.png',
      'rating': 4.3,
      'price': 54.99,
      'accessDays': 70,
    },
    {
      'title': 'Business Analytics',
      'author': 'By Jennifer Lee',
      'image': 'assets/images/tester.jpg',
      'rating': 4.6,
      'price': 74.99,
      'accessDays': 85,
    },
    {
      'title': 'Mobile App Design',
      'author': 'By David Kim',
      'image': 'assets/images/splash2.png',
      'rating': 4.7,
      'price': 64.99,
      'accessDays': 80,
    },
    {
      'title': 'Machine Learning Basics',
      'author': 'By Dr. Robert Smith',
      'image': 'assets/images/devop.png',
      'rating': 4.8,
      'price': 94.99,
      'accessDays': 110,
    },
    {
      'title': 'UI/UX Design with Figma',
      'author': 'By Maria Garcia',
      'image': 'assets/images/test.png',
      'rating': 4.5,
      'price': 59.99,
      'accessDays': 75,
    },
    {
      'title': 'Agile Project Management',
      'author': 'By Thomas Brown',
      'image': 'assets/images/splash2.png',
      'rating': 4.4,
      'price': 44.99,
      'accessDays': 65,
    },
    {
      'title': 'DevOps Engineering',
      'author': 'By Lisa Anderson',
      'image': 'assets/images/devop.png',
      'rating': 4.7,
      'price': 79.99,
      'accessDays': 90,
    },
  ];

  List<Map<String, dynamic>> get filteredCourses {
    return courses.where((course) {
      // Search filter
      bool matchesSearch =
          _searchQuery.isEmpty ||
          course['title'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          course['author'].toLowerCase().contains(_searchQuery.toLowerCase());

      // Rating filter
      bool matchesRating = course['rating'] >= _minRating;

      // Price filter
      bool matchesPrice = course['price'] <= _maxPrice;

      return matchesSearch && matchesRating && matchesPrice;
    }).toList();
  }

  void _showFilterDialog([BuildContext? dialogContext]) {
    showDialog(
      context: dialogContext ?? context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 16,
              child: Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Theme.of(context).brightness == Brightness.dark
                      ? Border.all(color: Colors.grey[700]!, width: 1)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with icon
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Color(0xFF6A4C93).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.tune,
                            color: Color(0xFF6A4C93),
                            size: 24,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Filter Courses',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.color,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            Icons.close,
                            color: Theme.of(context).iconTheme.color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),

                    // Rating Filter Section
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[800]?.withOpacity(0.3)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Theme.of(context).brightness == Brightness.dark
                            ? Border.all(color: Colors.grey[700]!, width: 1)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: Color(0xFFFFD700),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Minimum Rating',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.titleMedium?.color,
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Color(0xFF6A4C93),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  '${_minRating.toStringAsFixed(1)} ⭐',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Color(0xFF6A4C93),
                              inactiveTrackColor: Color(
                                0xFF6A4C93,
                              ).withOpacity(0.3),
                              thumbColor: Color(0xFF6A4C93),
                              overlayColor: Color(0xFF6A4C93).withOpacity(0.2),
                              thumbShape: RoundSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _minRating,
                              min: 0.0,
                              max: 5.0,
                              divisions: 10,
                              onChanged: (value) {
                                setDialogState(() {
                                  _minRating = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // Price Filter Section
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[800]?.withOpacity(0.3)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Theme.of(context).brightness == Brightness.dark
                            ? Border.all(color: Colors.grey[700]!, width: 1)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.currency_rupee,
                                color: Color(0xFF6A4C93),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Maximum Price',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.titleMedium?.color,
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Color(0xFF6A4C93),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  '₹${_maxPrice.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Color(0xFF6A4C93),
                              inactiveTrackColor: Color(
                                0xFF6A4C93,
                              ).withOpacity(0.3),
                              thumbColor: Color(0xFF6A4C93),
                              overlayColor: Color(0xFF6A4C93).withOpacity(0.2),
                              thumbShape: RoundSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _maxPrice,
                              min: 0.0,
                              max: 200.0,
                              divisions: 20,
                              onChanged: (value) {
                                setDialogState(() {
                                  _maxPrice = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setDialogState(() {
                                _minRating = 0.0;
                                _maxPrice = 200.0;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: Color(0xFF6A4C93)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.refresh,
                                  color: Color(0xFF6A4C93),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Reset',
                                  style: TextStyle(
                                    color: Color(0xFF6A4C93),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {});
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF6A4C93),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 2,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Apply Filters',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Only return the content, not a Scaffold, so Dashboard handles navigation
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search and Filter Section
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Theme.of(context).brightness == Brightness.dark
                        ? Border.all(color: Colors.grey[700]!, width: 1)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search courses...',
                      hintStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withOpacity(0.6),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Theme.of(
                          context,
                        ).iconTheme.color?.withOpacity(0.7),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          Icons.filter_list,
                          color: Theme.of(
                            context,
                          ).iconTheme.color?.withOpacity(0.7),
                        ),
                        onPressed: () => _showFilterDialog(context),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),

          // Course Grid
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: filteredCourses
                  .map(
                    (course) => Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: _buildCourseCard(
                        context,
                        imageAsset: course['image'],
                        title: course['title'],
                        author: course['author'],
                        rating: course['rating'],
                        price: course['price'],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCourseCard(
    BuildContext context, {
    required String imageAsset,
    required String title,
    required String author,
    required double rating,
    required double price,
  }) {
    final isWeb = MediaQuery.of(context).size.width > 800;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Theme.of(context).brightness == Brightness.dark
            ? Border.all(color: Colors.grey[700]!, width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: isWeb
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Enlarged Course Image (left)
                Container(
                  width: 160,
                  height: 120,
                  margin: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: AssetImage(imageAsset),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Course Info (center)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.color,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          author,
                          style: TextStyle(
                            fontSize: 15,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFFFF3CD),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    rating.toString(),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD97706),
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    Icons.star,
                                    color: Color(0xFFFFD700),
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Color(0xFFF59E0B),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Color(0xFFD97706),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '90 days access',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFD97706),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Price, Add to Wishlist, Start Course (right)
                Container(
                  width: 220,
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Price
                      Text(
                        '₹${price.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6A4C93),
                        ),
                      ),
                      SizedBox(height: 14),
                      // Add to Wishlist
                      GestureDetector(
                        onTap: () {
                          // Add to favorites logic here
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$title added to favorites!'),
                              backgroundColor: Color(0xFF6A4C93),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // TODO: Actually add to favorites service/model
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              color: Color(0xFF6A4C93),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Add to wishlist',
                              style: TextStyle(
                                color: Color(0xFF6A4C93),
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18),
                      // Start Course Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CourseDetailsPage(
                                  courseId: title,
                                  courseTitle: title,
                                  courseAuthor: author,
                                  courseImage: imageAsset,
                                  progress: 0.0,
                                  progressText: '0% completed',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF6A4C93),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                            shadowColor: Color(0xFF6A4C93).withOpacity(0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_arrow_rounded, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Start Course',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : // Mobile layout (unchanged)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CourseDetailsPage(
                      courseId: title,
                      courseTitle: title,
                      courseAuthor: author,
                      courseImage: imageAsset,
                      progress: 0.0,
                      progressText: '0% completed',
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              splashColor: Colors.blue.withOpacity(0.1),
              highlightColor: Colors.blue.withOpacity(0.05),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Theme.of(context).brightness == Brightness.dark
                      ? Border.all(color: Colors.grey[700]!, width: 1)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).shadowColor.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Course Image and Title Section
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Course Image
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: AssetImage(imageAsset),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          // Course Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall?.color,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  author,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                                  ),
                                ),
                                SizedBox(height: 8),
                                // Rating and Price Row
                                Row(
                                  children: [
                                    // Rating
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color(0xFFFFF3CD),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            rating.toString(),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFD97706),
                                            ),
                                          ),
                                          SizedBox(width: 2),
                                          Icon(
                                            Icons.star,
                                            color: Color(0xFFFFD700),
                                            size: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    // Price
                                    Text(
                                      '₹${price.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.headlineSmall?.color,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Color(0xFFF59E0B),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        size: 14,
                                        color: Color(0xFFD97706),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '90 days access',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFD97706),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Start Course Button (navigates to CourseDetailsPage)
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CourseDetailsPage(
                                  courseId: title,
                                  courseTitle: title,
                                  courseAuthor: author,
                                  courseImage: imageAsset,
                                  progress: 0.0,
                                  progressText: '0% completed',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF6A4C93),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                            shadowColor: Color(0xFF6A4C93).withOpacity(0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_arrow_rounded, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Start Course',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
