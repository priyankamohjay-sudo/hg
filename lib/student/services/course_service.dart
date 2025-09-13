import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';
import '../models/course.dart';
import '../models/dashboard_stats.dart';
import '../models/course_progress.dart';
import '../config/api_config.dart';
import 'api_client.dart';
import 'token_service.dart';

class CourseService {
  static final CourseService _instance = CourseService._internal();
  factory CourseService() => _instance;
  CourseService._internal();

  final ApiClient _apiClient = ApiClient();
  final Dio _dio = Dio();
  final TokenService _tokenService = TokenService();

  /// Get all courses from the API
  Future<List<Course>> getAllCourses({
    String? category,
    String? level,
    String? search,
    bool? published,
    String? instructor,
  }) async {
    try {
      debugPrint('🔍 Fetching all courses from API...');
      
      // Build query parameters
      Map<String, dynamic> queryParams = {};
      if (category != null) queryParams['category'] = category;
      if (level != null) queryParams['level'] = level;
      if (search != null && search.trim().isNotEmpty) queryParams['search'] = search.trim();
      if (published != null) queryParams['published'] = published.toString();
      if (instructor != null) queryParams['instructor'] = instructor;

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.allCourses,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        // Backend returns { success, message, data: { courses: [...] } }
        final wrapper = data['data'] as Map<String, dynamic>?;
        final list = wrapper != null ? wrapper['courses'] : data['courses'];
        
        if (list != null) {
          final coursesJson = list as List<dynamic>;
          final courses = coursesJson
              .map((courseJson) => Course.fromJson(courseJson))
              .toList();
          
          debugPrint('✅ Successfully fetched ${courses.length} courses');
          return courses;
        } else {
          debugPrint('❌ API returned success=false: ${data['message']}');
          throw Exception(data['message'] ?? 'Failed to fetch courses');
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        throw Exception(response.error?.message ?? 'Failed to fetch courses');
      }
    } catch (e) {
      debugPrint('❌ Error in getAllCourses: $e');
      rethrow;
    }
  }

  /// Get a specific course by ID
  Future<Course?> getCourseById(String courseId) async {
    try {
      debugPrint('🔍 Fetching course by ID: $courseId');
      
      final endpoint = '${ApiConfig.courseById}/$courseId';
      final response = await _apiClient.get<Map<String, dynamic>>(endpoint);

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        
        if (data['success'] == true && data['course'] != null) {
          final course = Course.fromJson(data['course']);
          debugPrint('✅ Successfully fetched course: ${course.title}');
          return course;
        } else if (data['course'] != null) {
          // Fallback for different response structure
          final course = Course.fromJson(data['course']);
          debugPrint('✅ Successfully fetched course: ${course.title}');
          return course;
        } else {
          debugPrint('❌ Course not found: ${data['message'] ?? 'Unknown error'}');
          return null;
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error in getCourseById: $e');
      return null;
    }
  }

  /// Get a specific course by slug
  Future<Course?> getCourseBySlug(String slug) async {
    try {
      debugPrint('🔍 Fetching course by slug: $slug');

      final endpoint = '${ApiConfig.courseBySlug}/$slug';
      final response = await _apiClient.get<Map<String, dynamic>>(endpoint);

      if (response.isSuccess && response.data != null) {
        final data = response.data!;

        if (data['success'] == true && data['data'] != null && data['data']['course'] != null) {
          final course = Course.fromJson(data['data']['course']);
          debugPrint('✅ Successfully fetched course: ${course.title}');
          return course;
        } else if (data['success'] == true && data['course'] != null) {
          // Fallback for direct course response
          final course = Course.fromJson(data['course']);
          debugPrint('✅ Successfully fetched course: ${course.title}');
          return course;
        } else if (data['course'] != null) {
          // Another fallback for different response structure
          final course = Course.fromJson(data['course']);
          debugPrint('✅ Successfully fetched course: ${course.title}');
          return course;
        } else {
          debugPrint('❌ Course not found: ${data['message'] ?? 'Unknown error'}');
          return null;
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error in getCourseBySlug: $e');
      return null;
    }
  }

  /// Get courses by category
  Future<List<Course>> getCoursesByCategory(String categoryId) async {
    try {
      debugPrint('🔍 Fetching courses by category: $categoryId');
      
      return await getAllCourses(category: categoryId);
    } catch (e) {
      debugPrint('❌ Error in getCoursesByCategory: $e');
      rethrow;
    }
  }

  /// Get courses by subcategory
  Future<List<Course>> getCoursesBySubcategory(String subcategoryId) async {
    try {
      debugPrint('🔍 Fetching courses by subcategory: $subcategoryId');

      final endpoint = '/courses/subcategory/$subcategoryId';
      final response = await _apiClient.get<Map<String, dynamic>>(endpoint);

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        // { success, message, data: { courses: [...], ... } }
        final wrapper = data['data'] as Map<String, dynamic>?;
        final list = wrapper != null ? wrapper['courses'] : data['courses'];

        if (list != null) {
          final coursesJson = list as List<dynamic>;
          final courses = coursesJson
              .map((courseJson) => Course.fromJson(courseJson))
              .toList();

          debugPrint('✅ Successfully fetched ${courses.length} courses for subcategory');
          return courses;
        } else {
          debugPrint('❌ API returned success=false: ${data['message']}');
          return [];
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Error in getCoursesBySubcategory: $e');
      return [];
    }
  }

  /// Search courses
  Future<List<Course>> searchCourses(String query) async {
    try {
      debugPrint('🔍 Searching courses with query: $query');
      
      if (query.trim().isEmpty) {
        return await getAllCourses();
      }
      
      return await getAllCourses(search: query);
    } catch (e) {
      debugPrint('❌ Error in searchCourses: $e');
      rethrow;
    }
  }

  /// Enroll in a course
  Future<bool> enrollInCourse(String courseId) async {
    try {
      debugPrint('📝 Enrolling in course: $courseId');
      
      final endpoint = ApiConfig.enrollCourse.replaceAll('{id}', courseId);
      final response = await _apiClient.post<Map<String, dynamic>>(endpoint);

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        
        if (data['success'] == true) {
          debugPrint('✅ Successfully enrolled in course');
          return true;
        } else {
          debugPrint('❌ Enrollment failed: ${data['message']}');
          return false;
        }
      } else {
        debugPrint('❌ Enrollment API request failed: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error in enrollInCourse: $e');
      return false;
    }
  }

  /// Add rating to a course
  Future<bool> addRating(String courseId, int rating, {String? review}) async {
    try {
      debugPrint('⭐ Adding rating to course: $courseId');
      
      final endpoint = '${ApiConfig.coursesEndpoint}/$courseId/ratings';
      final response = await _apiClient.post<Map<String, dynamic>>(
        endpoint,
        data: {
          'rating': rating,
          if (review != null) 'review': review,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        
        if (data['success'] == true) {
          debugPrint('✅ Successfully added rating');
          return true;
        } else {
          debugPrint('❌ Rating failed: ${data['message']}');
          return false;
        }
      } else {
        debugPrint('❌ Rating API request failed: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error in addRating: $e');
      return false;
    }
  }

  /// Get featured courses from API or fallback to general courses
  Future<List<Course>> getFeaturedCourses({int page = 1, int limit = 10}) async {
    try {
      debugPrint('🔄 Fetching featured courses...');
      
      // Check if user is authenticated
      if (!_tokenService.isAuthenticated) {
        debugPrint('⚠️ User not authenticated, using fallback featured courses');
        // Return high-rated courses from general courses as fallback
        final allCourses = await getAllCourses(published: true);
        final featuredCourses = allCourses
            .where((course) => course.averageRating >= 4.5)
            .toList()
          ..sort((a, b) => b.averageRating.compareTo(a.averageRating));
        return featuredCourses.take(limit).toList();
      }
      
      final response = await _dio.get(
        '${ApiConfig.baseUrl}courses/featured',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
        options: Options(
          headers: _tokenService.getAuthHeaders(),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        debugPrint('✅ Featured courses API response: $data');
        
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> coursesJson = data['data']['courses'] ?? [];
          return coursesJson.map((json) => Course.fromJson(json)).toList();
        } else {
          debugPrint('❌ API returned success=false: ${data['message']}');
          return [];
        }
      } else {
        debugPrint('❌ API request failed: ${response.statusMessage}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Error in getFeaturedCourses: $e');
      // Fallback to general courses on error
      try {
        final allCourses = await getAllCourses(published: true);
        final featuredCourses = allCourses
            .where((course) => course.averageRating >= 4.5)
            .toList()
          ..sort((a, b) => b.averageRating.compareTo(a.averageRating));
        return featuredCourses.take(limit).toList();
      } catch (fallbackError) {
        debugPrint('❌ Fallback also failed: $fallbackError');
        return [];
      }
    }
  }


  /// Get enrolled courses for the current user with progress data
  Future<List<Course>> getEnrolledCourses() async {
    try {
      debugPrint('📚 Fetching enrolled courses from: ${ApiConfig.baseUrl}${ApiConfig.enrolledCourses}');
      
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.enrolledCourses,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        debugPrint('📚 Enrolled courses response: $data');
        
        if (data['success'] == true && data['data'] != null && data['data']['courses'] != null) {
          final coursesJson = data['data']['courses'] as List<dynamic>;
          
          final courses = coursesJson.map((courseJson) {
            // Extract progress data from the enrolled course JSON
            final progressData = courseJson['progress'] ?? {};
            final progress = CourseProgress.fromJson(progressData);
            
            // Create Course object with progress information
            final course = Course.fromJson(courseJson);
            // Manually set progress fields since Course doesn't have copyWith
            return Course(
              id: course.id,
              title: course.title,
              slug: course.slug,
              description: course.description,
              price: course.price,
              instructor: course.instructor,
              thumbnail: course.thumbnail,
              category: course.category,
              subcategory: course.subcategory,
              level: course.level,
              published: course.published,
              enrolledStudents: course.enrolledStudents,
              averageRating: course.averageRating,
              introVideo: course.introVideo,
              sections: course.sections,
              totalVideos: course.totalVideos,
              totalDuration: course.totalDuration,
              createdAt: course.createdAt,
              updatedAt: course.updatedAt,
              // Legacy fields with progress data
              author: course.author,
              imageAsset: course.imageAsset,
              progress: progress.percentage / 100, // Convert to 0-1 range
              progressText: progress.formattedProgress,
              students: course.students,
              duration: course.duration,
              videoIds: course.videoIds,
              hasVideo: course.hasVideo,
              language: course.language,
            );
          }).toList();
          
          debugPrint('✅ Successfully fetched ${courses.length} enrolled courses with progress');
          return courses;
        } else {
          debugPrint('❌ API returned success=false or invalid structure: ${data['message']}');
          return [];
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Error in getEnrolledCourses: $e');
      return [];
    }
  }


  /// Get favorite courses for the current user
  Future<List<Course>> getFavoriteCourses() async {
    try {
      debugPrint('❤️ Fetching favorite courses');
      
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.favoriteCourses,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        
        if (data['success'] == true && data['courses'] != null) {
          final coursesJson = data['courses'] as List<dynamic>;
          final courses = coursesJson
              .map((courseJson) => Course.fromJson(courseJson))
              .toList();
          
          debugPrint('✅ Successfully fetched ${courses.length} favorite courses');
          return courses;
        } else {
          debugPrint('❌ API returned success=false: ${data['message']}');
          return [];
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return [];
      }
    } catch (e) {
      return [];
    }
  }


  /// Get dashboard statistics for the current user
  Future<DashboardStats?> getDashboardStats() async {
    try {
      debugPrint('📊 Fetching dashboard stats from: ${ApiConfig.baseUrl}${ApiConfig.dashboardStats}');
      
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.dashboardStats,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        debugPrint('📊 Dashboard stats response: $data');
        
        if (data['success'] == true && data['data'] != null) {
          final stats = DashboardStats.fromJson(data['data']);
          debugPrint('✅ Successfully fetched dashboard stats');
          return stats;
        } else {
          debugPrint('❌ API returned success=false: ${data['message']}');
          return null;
        }
      } else {
        debugPrint('❌ API request failed: ${response.error?.message}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error in getDashboardStats: $e');
      return null;
    }
  }

  /// Get popular courses from the API
  Future<List<Course>> getPopularCourses() async {
    try {
      debugPrint('🔥 Fetching popular courses from API...');
      
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.popularCourses,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        // Backend returns { success, message, data: { courses: [...] } }
        final wrapper = data['data'] as Map<String, dynamic>?;
        final list = wrapper != null ? wrapper['courses'] : data['courses'];
        
        if (list != null) {
          final courses = (list as List)
              .map((json) => Course.fromJson(json as Map<String, dynamic>))
              .toList();
          debugPrint('✅ Successfully fetched ${courses.length} popular courses');
          return courses;
        }
      }
      
      debugPrint('❌ No popular courses found in response');
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching popular courses: $e');
      return [];
    }
  }

  /// Get recommended courses from the API
  Future<List<Course>> getRecommendedCourses() async {
    try {
      debugPrint('🎯 Fetching recommended courses from API...');
      
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.recommendedCourses,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        // Backend returns { success, message, data: { courses: [...] } }
        final wrapper = data['data'] as Map<String, dynamic>?;
        final list = wrapper != null ? wrapper['courses'] : data['courses'];
        
        if (list != null) {
          final courses = (list as List)
              .map((json) => Course.fromJson(json as Map<String, dynamic>))
              .toList();
          debugPrint('✅ Successfully fetched ${courses.length} recommended courses');
          return courses;
        }
      }
      
      debugPrint('❌ No recommended courses found in response');
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching recommended courses: $e');
      return [];
    }
  }
}
