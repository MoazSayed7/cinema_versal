import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/cinema.dart';
import '../../../theme/app_colors.dart';
import 'cinema_marker.dart';
import 'user_marker.dart';

/// OpenStreetMap map with the user and the cinemas around.
class CinemasMap extends StatelessWidget {
  final MapController controller;
  final LatLng me;
  final List<Cinema> cinemas;
  final int? selectedIndex;
  final ValueChanged<int> onCinemaTap;

  const CinemasMap({
    super.key,
    required this.controller,
    required this.me,
    required this.cinemas,
    required this.selectedIndex,
    required this.onCinemaTap,
  });

  @override
  Widget build(BuildContext context) {
    // Zoom so the user and the 3 nearest cinemas are all on the map.
    final points = [
      me,
      for (final cinema in cinemas.take(3)) LatLng(cinema.lat, cinema.lon),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: me,
          initialZoom: 13,
          initialCameraFit: cinemas.isEmpty
              ? null
              : CameraFit.coordinates(
                  coordinates: points,
                  padding: const EdgeInsets.all(40),
                  maxZoom: 15,
                ),
          backgroundColor: AppColors.surface,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            // OpenStreetMap asks every app to say who it is
            userAgentPackageName: 'com.cinemaversal.app',
            // dark map, so it matches the app and is easy on the eyes
            tileBuilder: darkModeTileBuilder,
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: me,
                width: 40,
                height: 40,
                child: const UserMarker(),
              ),
              for (int i = 0; i < cinemas.length; i++)
                Marker(
                  point: LatLng(cinemas[i].lat, cinemas[i].lon),
                  width: selectedIndex == i ? 36 : 28,
                  height: selectedIndex == i ? 36 : 28,
                  child: CinemaMarker(
                    number: i + 1,
                    selected: selectedIndex == i,
                    onTap: () => onCinemaTap(i),
                  ),
                ),
            ],
          ),
          // OpenStreetMap's license says we must show this
          SimpleAttributionLayer.singleLink(
            text: '© OpenStreetMap',
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textMuted,
            onTap: () => launchUrl(
              Uri.parse('https://openstreetmap.org/copyright'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
    );
  }
}
