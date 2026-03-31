import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import 'package:flutter_exam2/models/fair_model.dart';
import 'package:flutter_exam2/models/participation_model.dart';
import 'package:flutter_exam2/services/location_service.dart';
import 'package:flutter_exam2/services/storage_service.dart';
import 'package:flutter_exam2/screens/history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Position? _currentPosition;
  String _address = "Locating...";
  FairModel? _nearestFair;
  double _distanceToFair = 0.0;
  bool _isAtFair = false;
  int _totalPoints = 0;
  
  final MapController _mapController = MapController();
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _loadTotalPoints();
    await _fetchLocationAndUpdate();
  }

  Future<void> _loadTotalPoints() async {
    final points = await StorageService.getTotalPoints();
    setState(() {
      _totalPoints = points;
    });
  }

  Future<void> _fetchLocationAndUpdate() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      Position? position = await LocationService.getCurrentLocation();
      if (position != null) {
        String addr = await LocationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        FairModel? nearest = LocationService.getNearestFair(
          position.latitude,
          position.longitude,
        );

        double dist = 0.0;
        bool isAt = false;
        if (nearest != null) {
          dist = LocationService.getDistanceToFair(
            position.latitude,
            position.longitude,
            nearest,
          );
          isAt = LocationService.isUserAtFair(
            position.latitude,
            position.longitude,
            nearest,
          );
        }

        setState(() {
          _currentPosition = position;
          _address = addr;
          _nearestFair = nearest;
          _distanceToFair = dist;
          _isAtFair = isAt;
          _isLoadingLocation = false;
        });

        // Center map on user
        _mapController.move(
          LatLng(position.latitude, position.longitude),
          15.0,
        );
      } else {
        setState(() {
          _address = "Location permission denied or disabled.";
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      setState(() {
        _address = "Error fetching location.";
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _joinFair() async {
    if (_nearestFair == null || !_isAtFair) return;

    // Check if already joined today
    bool alreadyJoined = await StorageService.hasJoinedFairToday(_nearestFair!.name);
    if (alreadyJoined) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("You have already joined ${_nearestFair!.name} today!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Save participation
    final record = ParticipationModel(
      fairName: _nearestFair!.name,
      points: _nearestFair!.points,
      timestamp: DateTime.now(),
    );

    await StorageService.addParticipation(record);
    
    // Refresh points
    await _loadTotalPoints();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Successfully joined ${_nearestFair!.name}! +${_nearestFair!.points} Points"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Marker> markers = [];
    List<CircleMarker> circles = [];
    List<Polyline> polylines = [];

    if (_currentPosition != null) {
      markers.add(
        Marker(
          point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          width: 40,
          height: 40,
          child: const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
        ),
      );
    }

    if (_nearestFair != null) {
      markers.add(
        Marker(
          point: LatLng(_nearestFair!.latitude, _nearestFair!.longitude),
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.red, size: 40),
        ),
      );
      
      circles.add(
        CircleMarker(
          point: LatLng(_nearestFair!.latitude, _nearestFair!.longitude),
          color: Colors.red.withOpacity(0.2),
          borderStrokeWidth: 2,
          borderColor: Colors.red,
          useRadiusInMeter: true,
          radius: _nearestFair!.radiusInMeters,
        ),
      );

      if (_currentPosition != null) {
        polylines.add(
          Polyline(
            points: [
              LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
              LatLng(_nearestFair!.latitude, _nearestFair!.longitude),
            ],
            color: Colors.indigo,
            strokeWidth: 3.0,
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fair Explorer'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(
              'P $_totalPoints',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(3.1390, 101.6869), // Default KL
                initialZoom: 12.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                  userAgentPackageName: 'com.example.flutter_exam2',
                ),
                PolylineLayer(polylines: polylines),
                CircleLayer(circles: circles),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Your Location",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo),
                        ),
                        if (_isLoadingLocation)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.indigo),
                            onPressed: _fetchLocationAndUpdate,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          )
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _address,
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const Divider(height: 24),
                    
                    if (_nearestFair != null) ...[
                      Text(
                        "Nearest Fair / ${_nearestFair!.name}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.flag, color: Colors.red, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            _distanceToFair > 1000 
                                ? '${(_distanceToFair / 1000).toStringAsFixed(2)} km away' 
                                : '${_distanceToFair.toStringAsFixed(0)} meters away',
                            style: const TextStyle(fontSize: 15, color: Colors.black87),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _isAtFair ? Colors.green.shade50 : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _isAtFair ? Colors.green : Colors.red),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isAtFair ? Icons.check : Icons.close,
                                color: _isAtFair ? Colors.green : Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isAtFair ? "Valid Check-In Radius" : "Target Outside Radius",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _isAtFair ? Colors.green : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isAtFair ? _joinFair : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "Join Fair",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ] else ...[
                      const Center(
                        child: Text("No fairs configured yet."),
                      ),
                    ],

                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        "Designed by LEE TONG QING",
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
