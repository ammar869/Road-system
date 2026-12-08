// Map screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';
import '../../app/providers.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  MaplibreMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RDRPS Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Stack(
        children: [
          // MapLibre Map
          MaplibreMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(33.6844, 73.0479), // Islamabad default
              zoom: 12,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
              _addStyle();
            },
            styleString: _getStyleString(),
          ),

          // User info overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.lime,
                      child: Text(
                        user?.fullName[0].toUpperCase() ?? 'U',
                        style: const TextStyle(
                            color: AppTheme.graphite,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'User',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Role: ${user?.role ?? 'unknown'}',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.graphite.withOpacity(0.7)),
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text(user?.role.toUpperCase() ?? 'GUEST'),
                      backgroundColor: AppTheme.lime,
                      labelStyle: const TextStyle(
                          color: AppTheme.graphite,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Action buttons
          Positioned(
            bottom: 100,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'current_location',
                  onPressed: _goToCurrentLocation,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'add_report',
                  onPressed: _navigateToReportWizard,
                  backgroundColor: AppTheme.lime,
                  foregroundColor: AppTheme.graphite,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addStyle() {
    // Style will be applied via styleString
  }

  String _getStyleString() {
    // Using OpenFreeMap style for development
    return 'https://demotiles.maplibre.org/style.json';
  }

  void _goToCurrentLocation() {
    // TODO: Implement geolocator
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Current location - TODO: implement geolocator')),
    );
  }

  void _navigateToReportWizard() {
    // Only citizens can create reports
    final user = ref.read(authControllerProvider).user;
    if (user?.isCitizen ?? false) {
      context.go('/report/new');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only citizens can submit reports')),
      );
    }
  }
}
