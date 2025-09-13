import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:fluttertest/student/screens/group/GroupsPage_Tab.dart';
import 'package:fluttertest/student/providers/app_state_provider.dart';
import 'package:fluttertest/student/providers/navigation_provider.dart';
import '../courses/AllCoursesPage.dart';
import 'HomePage_Tab.dart';
import '../courses/CoursesPage_Tab.dart';
import '../account/ProfilePage_Tab.dart';
import 'CartPage.dart';
import 'FavoritesPage.dart';

// CartService class definition
class CartService extends ChangeNotifier {
  int cartCount = 0;

  void addToCart() {
    cartCount++;
    notifyListeners();
  }

  void removeFromCart() {
    if (cartCount > 0) cartCount--;
    notifyListeners();
  }

  void clearCart() {
    cartCount = 0;
    notifyListeners();
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  final TextEditingController _searchController = TextEditingController();
  final CartService _cartService = CartService();
  int _cartCount = 0;
  bool _isSearchExpanded = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animationController.forward();

    // Initialize cart count and listen to changes
    _cartCount = _cartService.cartCount;
    _cartService.addListener(_onCartChanged);

    // Listen for focus changes to collapse search when focus is lost
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus && _isSearchExpanded) {
        setState(() {
          _isSearchExpanded = false;
        });
        _searchController.clear();
      }
    });
  }

  void _onCartChanged() {
    if (mounted) {
      setState(() {
        _cartCount = _cartService.cartCount;
      });
    }
  }

  @override
  void dispose() {
    _cartService.removeListener(_onCartChanged);
    _animationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      appState.setSelectedRole(args['role'] ?? '');
      appState.setSelectedLanguage(args['language'] ?? '');
    }
  }

  // Method to get current tab content with animation
  Widget _getCurrentTabContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: _getTabWidget(),
    );
  }

  Widget _getTabWidget() {
    return Consumer2<AppStateProvider, NavigationProvider>(
      builder: (context, appState, navigation, child) {
        final currentIndex = navigation.currentIndex;
        final selectedLanguage = appState.selectedLanguage;
        final selectedRole = appState.selectedRole;

        switch (currentIndex) {
          case 0:
            return HomePageTab(
              key: const ValueKey(0),
              selectedLanguage: selectedLanguage,
            );
          case 1:
            return AllCoursesPage(
              key: const ValueKey(1),
              selectedLanguage: selectedLanguage,
            );
          case 2:
            return CoursesPageTab(
              key: const ValueKey(2),
              selectedLanguage: selectedLanguage,
            );
          case 3:
            return GroupPageTab(
              key: const ValueKey(3),
              selectedLanguage: selectedLanguage,
            );
          case 4:
            return ProfilePageTab(
              key: const ValueKey(4),
              selectedRole: selectedRole,
              selectedLanguage: selectedLanguage,
            );
          default:
            return HomePageTab(
              key: const ValueKey(0),
              selectedLanguage: selectedLanguage,
            );
        }
      },
    );
  }

  Widget _buildNotificationIcon() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notifications feature coming soon!')),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.notifications_outlined,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildSearchIcon() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      width: _isSearchExpanded ? double.infinity : 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: _isSearchExpanded
            ? Border.all(color: Colors.white.withOpacity(0.4), width: 1)
            : null,
      ),
      child: _isSearchExpanded
          ? Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search courses...',
                      hintStyle: TextStyle(color: Colors.white70, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Search feature coming soon!'),
                          ),
                        );
                      }
                      setState(() {
                        _isSearchExpanded = false;
                      });
                      _searchController.clear();
                    },
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isSearchExpanded = false;
                    });
                    _searchController.clear();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white70,
                      size: 18,
                    ),
                  ),
                ),
              ],
            )
          : GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _isSearchExpanded = true;
                });
                // Focus the text field after a short delay to ensure the animation completes
                Future.delayed(const Duration(milliseconds: 350), () {
                  _searchFocusNode.requestFocus();
                });
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                child: const Icon(Icons.search, color: Colors.white, size: 22),
              ),
            ),
    );
  }

  Widget _buildFavoritesIcon() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FavoritesPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.favorite_border, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildCartIcon() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CartPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              color: Colors.white,
              size: 22,
            ),
            if (_cartCount > 0)
              Positioned(
                right: -5,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red[600],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        spreadRadius: 0,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  constraints: const BoxConstraints(),
                  child: Text(
                    _cartCount > 99 ? '99+' : _cartCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 0.8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    return Consumer<NavigationProvider>(
      builder: (context, navigation, child) {
        final isSelected = navigation.currentIndex == index;

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            navigation.setCurrentIndex(index); // Always use provider
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: isSelected
                  ? Border.all(color: Colors.white.withOpacity(0.3), width: 1)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        spreadRadius: 0,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: isSelected ? 1.1 : 1.0,
              child: Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.65),
                size: 26,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        // Use sidebar layout for web/desktop/macbook (width > 800px)
        if (screenWidth > 800) {
          return _buildWebLayout();
        } else {
          return _buildMobileLayout();
        }
      },
    );
  }

  // Web Layout with Sidebar
  Widget _buildWebLayout() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF2e2d2f)
          : const Color(0xFFF6F4FB),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            decoration: BoxDecoration(
              color: isDark ? const Color(0x2e2d2f) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                // Logo/Brand Section
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF5F299E), Color(0xFF7C3AED)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.school,
                          color: Color(0xFF5F299E),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'MI SKILLS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Navigation Menu
                Expanded(
                  child: Consumer<NavigationProvider>(
                    builder: (context, navigation, child) {
                      return Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildSidebarItem(
                            Icons.dashboard_outlined,
                            'Dashboard',
                            0,
                            navigation.currentIndex == 0,
                          ),
                          _buildSidebarItem(
                            Icons.language_outlined,
                            'All Courses',
                            1,
                            navigation.currentIndex == 1,
                          ),
                          _buildSidebarItem(
                            Icons.play_circle_outline,
                            'My Courses',
                            2,
                            navigation.currentIndex == 2,
                          ),
                          _buildSidebarItem(
                            Icons.group_outlined,
                            'Groups',
                            3,
                            navigation.currentIndex == 3,
                          ),
                          _buildSidebarItem(
                            Icons.person_outline,
                            'Profile',
                            4,
                            navigation.currentIndex == 4,
                          ),

                          const Divider(height: 40, color: Colors.grey),

                          // Additional Menu Items
                          _buildSidebarItem(
                            Icons.favorite_outline,
                            'Favorites',
                            -1,
                            false,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FavoritesPage(),
                                ),
                              );
                            },
                          ),
                          _buildSidebarItem(
                            Icons.shopping_cart_outlined,
                            'Cart',
                            -1,
                            false,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CartPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // User Profile Section at Bottom
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2e2d2f) : Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF5F299E),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'John Doe',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Student',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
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

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Top Header
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0x28282b) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Consumer<NavigationProvider>(
                          builder: (context, navigation, child) {
                            final titles = [
                              'Dashboard',
                              'All Courses',
                              'My Courses',
                              'Groups',
                              'Profile',
                            ];
                            return Text(
                              titles[navigation.currentIndex],
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF28282b),
                                letterSpacing: 1.1,
                              ),
                            );
                          },
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.notifications_outlined,
                                color: isDark
                                    ? Colors.white70
                                    : const Color(0xFF5F299E),
                              ),
                              onPressed: () {},
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FavoritesPage(),
                                  ),
                                );
                              },
                              child: Icon(
                                Icons.favorite_border,
                                color: isDark
                                    ? Colors.white70
                                    : const Color(0xFF5F299E),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CartPage(),
                                  ),
                                );
                              },
                              child: Stack(
                                children: [
                                  Icon(
                                    Icons.shopping_cart_outlined,
                                    color: isDark
                                        ? Colors.white70
                                        : const Color(0xFF5F299E),
                                  ),
                                  if (_cartCount > 0)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          _cartCount > 99
                                              ? '99+'
                                              : _cartCount.toString(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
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

                // Content Area
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2e2d2f)
                          : const Color(0xFFF6F4FB),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: _getCurrentTabContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Mobile Layout
  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Fixed App Bar that stays on top
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5F299E), Color(0xFF5F299E), Color(0xFF5F299E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  if (_isSearchExpanded) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _buildSearchIcon(),
                      ),
                    ),
                  ] else ...[
                    const Spacer(),
                    _buildSearchIcon(),
                    const SizedBox(width: 12),
                    _buildNotificationIcon(),
                    const SizedBox(width: 12),
                    _buildFavoritesIcon(),
                    const SizedBox(width: 12),
                    _buildCartIcon(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Content Section with enhanced transition
            Transform.translate(
              offset: const Offset(0, -25),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: _getCurrentTabContent(),
              ),
            ),
          ],
        ),
      ),
      // Enhanced Bottom Navigation Bar
      bottomNavigationBar: Container(
        height: 85,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF5F299E), Color(0xFF5F299E), Color(0xFF5F299E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5F299E).withOpacity(0.4),
              spreadRadius: 0,
              blurRadius: 25,
              offset: const Offset(0, -12),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 0,
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 0),
                  _buildNavItem(Icons.language_rounded, 1),
                  _buildNavItem(Icons.class_, 2),
                  _buildNavItem(Icons.groups, 3),
                  _buildNavItem(Icons.person_rounded, 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Sidebar Menu Item
  Widget _buildSidebarItem(
    IconData icon,
    String title,
    int index,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap:
              onTap ??
              () {
                if (index >= 0) {
                  Provider.of<NavigationProvider>(
                    context,
                    listen: false,
                  ).setCurrentIndex(index);
                }
              },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF5F299E).withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? const Color(0xFF5F299E)
                      : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF5F299E)
                        : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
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
