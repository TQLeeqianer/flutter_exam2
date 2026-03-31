import 'package:flutter_exam2/models/participation_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyHistory = 'participation_history';

  /// Save a new participation record
  static Future<void> addParticipation(ParticipationModel participation) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing history
    List<String> historyStrings = prefs.getStringList(_keyHistory) ?? [];
    
    // Add new record
    historyStrings.add(participation.toJson());
    
    // Save back
    await prefs.setStringList(_keyHistory, historyStrings);
  }

  /// Retrieve all participation records
  static Future<List<ParticipationModel>> getParticipations() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historyStrings = prefs.getStringList(_keyHistory) ?? [];
    
    return historyStrings
        .map((str) => ParticipationModel.fromJson(str))
        .toList();
  }

  /// Calculate total points earned
  static Future<int> getTotalPoints() async {
    List<ParticipationModel> history = await getParticipations();
    int total = 0;
    for (var record in history) {
      total += record.points;
    }
    return total;
  }
  
  /// Check if the user has already joined a specific fair today (to prevent duplicate joins)
  static Future<bool> hasJoinedFairToday(String fairName) async {
    List<ParticipationModel> history = await getParticipations();
    DateTime now = DateTime.now();
    
    for (var record in history) {
      // If same fair name AND happens on the same day, return true
      if (record.fairName == fairName &&
          record.timestamp.year == now.year &&
          record.timestamp.month == now.month &&
          record.timestamp.day == now.day) {
        return true;
      }
    }
    return false;
  }
}
