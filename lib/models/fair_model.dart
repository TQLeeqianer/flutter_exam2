class FairModel {
  final String name;
  final double latitude;
  final double longitude;
  final double radiusInMeters;
  final int points;

  const FairModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusInMeters,
    required this.points,
  });

  // Hardcoded list of locations (e.g. Mid Valley, Paradigm Mall, etc.)
  static const List<FairModel> predefinedFairs = [
    FairModel(
      name: 'Southern University College (Test)',
      latitude: 1.5342,   
      longitude: 103.6814, 
      radiusInMeters: 2000.0, 
      points: 20,
    ),
    FairModel(
      name: 'Paradigm Mall, JB',
      latitude: 1.5147,
      longitude: 103.6816,
      radiusInMeters: 1500.0,
      points: 30,
    ),
    FairModel(
      name: 'Sutera Mall',
      latitude: 1.5173,
      longitude: 103.6681,
      radiusInMeters: 1500.0,
      points: 40,
    ),
    FairModel(
      name: 'AEON Mall Taman Universiti',
      latitude: 1.5435,
      longitude: 103.6263,
      radiusInMeters: 1500.0,
      points: 25,
    ),
    FairModel(
      name: 'Safari City',
      latitude: 1.5342,
      longitude: 103.6814,
      radiusInMeters: 1500.0,
      points: 50,
    ),
  ];
}
