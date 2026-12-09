/// Review status of a suspicious request. The names match the API values.
enum LogStatus {
  waiting,
  flagged,
  cleared;

  static LogStatus parse(String? value) => LogStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => LogStatus.waiting,
      );
}

/// One entry of the moderation log. Matches an item returned by
/// `GET /api/logs/` and by `POST /api/logs/<id>/review/`.
class SuspiciousLog {
  const SuspiciousLog({
    required this.id,
    required this.username,
    required this.arguments,
    required this.status,
    required this.statusLabel,
  });

  final int id;

  /// The user who sent the suspicious request.
  final String username;

  /// What they searched for, e.g. ["bcdfg", "Hit rate limit"].
  final List<String> arguments;

  final LogStatus status;

  /// Human readable status from the server, e.g. "Waiting".
  final String statusLabel;

  factory SuspiciousLog.fromJson(Map<String, dynamic> json) {
    final status = LogStatus.parse(json['status'] as String?);
    final raw = json['arguments'];
    return SuspiciousLog(
      id: json['id'] as int,
      username: (json['username'] as String?) ?? '',
      // The server stores arguments as free-form JSON, so be forgiving.
      arguments: raw is List ? raw.map((e) => e.toString()).toList() : const [],
      status: status,
      statusLabel: (json['status_display'] as String?) ??
          (status.name[0].toUpperCase() + status.name.substring(1)),
    );
  }
}