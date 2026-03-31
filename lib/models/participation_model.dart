import 'dart:convert';

class ParticipationModel {
  final String fairName;
  final int points;
  final DateTime timestamp;

  ParticipationModel({
    required this.fairName,
    required this.points,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'fairName': fairName,
      'points': points,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ParticipationModel.fromMap(Map<String, dynamic> map) {
    return ParticipationModel(
      fairName: map['fairName'] ?? '',
      points: map['points']?.toInt() ?? 0,
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  String toJson() => json.encode(toMap());

  factory ParticipationModel.fromJson(String source) =>
      ParticipationModel.fromMap(json.decode(source));
}
