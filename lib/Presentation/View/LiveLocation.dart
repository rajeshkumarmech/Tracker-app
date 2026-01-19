import 'dart:math';
import 'package:eventbooking/Core/Constant/constapikey.dart';
import 'package:eventbooking/Data/Service/MqttService.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class LiveLocationMapScreen extends StatefulWidget {
  const LiveLocationMapScreen({super.key});

  @override
  State<LiveLocationMapScreen> createState() => _LiveLocationMapScreenState();
}

class _LiveLocationMapScreenState extends State<LiveLocationMapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentLocation;
  LatLng? _dropLocation;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  late PolylinePoints polylinePoints;
  double _distanceKm = 0.0;

  final MqttService mqttService = MqttService();
  final Map<String, Marker> _agentMarkers = {};

  final String googleApiKey = Apikey().googleApiKey;

  @override
  void initState() {
    super.initState();
    polylinePoints = PolylinePoints(apiKey: googleApiKey);

    // Get current location
    getCurrentLocation();

    // Connect MQTT for live agent tracking
    mqttService.onLocationUpdate = _updateAgentLocation;
    mqttService.connect();
  }

  void _updateAgentLocation(String agentId, double lat, double lng) {
    setState(() {
      _agentMarkers[agentId] = Marker(
        markerId: MarkerId(agentId),
        position: LatLng(lat, lng),
        infoWindow: InfoWindow(title: "Agent $agentId"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      );
    });
  }

  Future<void> getCurrentLocation() async {
    Location location = Location();

    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    LocationData locationData = await location.getLocation();
    if (locationData.latitude == null || locationData.longitude == null) return;

    setState(() {
      _currentLocation = LatLng(
        locationData.latitude!,
        locationData.longitude!,
      );
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLocation!, 16),
    );
    await getPolyline();
  }
// Polyline
  Future<void> getPolyline() async {
    if (_currentLocation == null) return;

    // Example destination (you can set dynamically)
    LatLng destination = _dropLocation ?? const LatLng(11.4680, 77.7004);
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(
          _currentLocation!.latitude,
          _currentLocation!.longitude,
        ),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isEmpty) return;

    List<LatLng> coords = result.points
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();

    setState(() {
      // Current user + destination markers
      _markers = {
        Marker(
          markerId: const MarkerId("destination"),
          position: destination,
          infoWindow: const InfoWindow(title: "Drop Location"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
        Marker(
          markerId: const MarkerId("current"),
          position: _currentLocation!,
          infoWindow: const InfoWindow(title: "You"),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      };

      // Polyline
      _polylines = {
        Polyline(
          polylineId: const PolylineId("route"),
          color: Colors.blue,
          width: 4,
          points: coords,
        ),
      };

      _distanceKm = calculateDistance(coords);
    });

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        min(_currentLocation!.latitude, destination.latitude),
        min(_currentLocation!.longitude, destination.longitude),
      ),
      northeast: LatLng(
        max(_currentLocation!.latitude, destination.latitude),
        max(_currentLocation!.longitude, destination.longitude),
      ),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
  }
//Distance calculation
  double calculateDistance(List<LatLng> points) {
    double totalDistance = 0;
    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += Geolocator.distanceBetween(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }
    return totalDistance / 1000; // meters → km
  }

  @override
  Widget build(BuildContext context) {
    if (_currentLocation == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: width,
            height: height,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLocation!,
                zoom: 16,
              ),
              myLocationEnabled: true,
              markers: _markers,
              polylines: _polylines,
              onMapCreated: (controller) => _mapController = controller,
              onTap: (latLng) {
                _dropLocation = latLng;
                getPolyline();
              },
            ),
          ),
          Positioned(
            bottom: height * 0.15,
            left: width * 0.04,
            right: width * 0.04,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: height * 0.02,
                  horizontal: width * 0.04,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Distance", style: TextStyle(fontSize: 16)),
                    Text(
                      "${_distanceKm.toStringAsFixed(2)} km",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
