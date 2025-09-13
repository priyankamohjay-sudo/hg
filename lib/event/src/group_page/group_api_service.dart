import 'dart:convert';
import '../core/api/api_client.dart';

class GroupApiService {
  final ApiClient _apiClient;

  GroupApiService(this._apiClient);

  Future<List<Group>> listGroups({int page = 1, int limit = 50}) async {
    try {
      final response = await _apiClient.get('/groups?page=$page&limit=$limit');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> rawList = const [];
        if (data is Map<String, dynamic>) {
          final dataNode = data['data'];
          if (dataNode is Map<String, dynamic> && dataNode['groups'] is List) {
            rawList = dataNode['groups'] as List<dynamic>;
          } else if (data['groups'] is List) {
            rawList = data['groups'] as List<dynamic>;
          } else if (dataNode is List) {
            rawList = dataNode;
          } else if (data['items'] is List) {
            rawList = data['items'] as List<dynamic>;
          }
        } else if (data is List) {
          rawList = data;
        }

        return rawList
            .whereType<Map<String, dynamic>>()
            .map((j) => Group.fromJson(j))
            .toList();
      } else {
        throw Exception('Failed to load groups: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load groups: ${e.toString()}');
    }
  }

  Future<Group> getGroupById(String groupId) async {
    try {
      final response = await _apiClient.get('/groups/$groupId');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final json = (data is Map && data['data'] is Map)
            ? data['data'] as Map<String, dynamic>
            : (data is Map<String, dynamic> ? data : <String, dynamic>{});
        return Group.fromJson(json);
      } else {
        throw Exception('Failed to load group: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load group: ${e.toString()}');
    }
  }
}

class Group {
  final String id;
  final String name;
  final String description;
  final int memberCount;
  final String adminName;
  final String? imageUrl;

  Group({
    required this.id,
    required this.name,
    required this.description,
    required this.memberCount,
    required this.adminName,
    this.imageUrl,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    final members = json['members'] as List<dynamic>?;
    return Group(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Untitled Group',
      description: json['description']?.toString() ?? '',
      memberCount: json['memberCount'] is int
          ? json['memberCount'] as int
          : (members?.length ??
                int.tryParse(json['memberCount']?.toString() ?? '0') ??
                0),
      adminName:
          (json['admin'] is Map
              ? (json['admin']['name']?.toString())
              : json['adminName']?.toString()) ??
          'Unknown Admin',
      imageUrl: json['image']?.toString() ?? json['imageUrl']?.toString(),
    );
  }
}
