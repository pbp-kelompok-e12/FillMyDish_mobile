import 'dart:convert';
import 'dart:typed_data';

class ProfileConnection {
  const ProfileConnection({required this.platform, required this.url});

  final String platform;
  final String url;
}

class ProfileData {
  const ProfileData({
    required this.username,
    required this.fullName,
    required this.email,
    required this.dateOfBirth,
    required this.bio,
    required this.connections,
    this.profileImageBytes,
    this.profileImageUrl,
  });

  final String username;
  final String fullName;
  final String email;
  final DateTime? dateOfBirth;
  final String bio;
  final List<ProfileConnection> connections;
  final Uint8List? profileImageBytes;
  final String? profileImageUrl;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date_of_birth'] as String?;
    final rawConnections = json['connections'];
    return ProfileData(
      username: json['username'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dateOfBirth: rawDate == null || rawDate.isEmpty
          ? null
          : DateTime.tryParse(rawDate),
      bio: json['bio'] as String? ?? '',
      profileImageUrl: json['profile_image'] as String?,
      connections: rawConnections is List
          ? rawConnections
                .whereType<Map<String, dynamic>>()
                .map(
                  (connection) => ProfileConnection(
                    platform: connection['platform'] as String? ?? '',
                    url: connection['url'] as String? ?? '',
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, String> toMultipartFields() => {
    'username': username,
    'full_name': fullName,
    'email': email,
    'date_of_birth': dateOfBirth == null
        ? ''
        : '${dateOfBirth!.year.toString().padLeft(4, '0')}-'
              '${dateOfBirth!.month.toString().padLeft(2, '0')}-'
              '${dateOfBirth!.day.toString().padLeft(2, '0')}',
    'bio': bio,
    'connections': jsonEncode(
      connections
          .map(
            (connection) => {
              'platform': connection.platform,
              'url': connection.url,
            },
          )
          .toList(),
    ),
  };
}
