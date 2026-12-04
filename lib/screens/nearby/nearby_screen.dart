import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/cinema.dart';
import '../../services/cinema_service.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_tabs.dart';
import '../../widgets/message_view.dart';
import '../../widgets/round_icon_button.dart';
import '../../widgets/screen_title.dart';
import 'widgets/cinema_list.dart';
import 'widgets/cinemas_map.dart';
import 'widgets/location_problem_view.dart';

/// Cinemas tab: GPS position -> cinemas around (OpenStreetMap) -> map + list.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final MapController _mapController = MapController();

  // tells us when the user comes back to the app (e.g. from the settings)
  late final AppLifecycleListener _lifecycle;
  bool _sentToSettings = false;

  bool _started = false; // did we look for cinemas yet?
  bool _loading = false;
  LocationProblem? _locationProblem; // GPS off, no permission...
  bool _serverError = false; // no internet / map server down
  LatLng? _me;
  List<Cinema> _cinemas = [];
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    // All tabs are built when the app starts, but we only ask for the
    // location when the user really opens this tab.
    AppTabs.current.addListener(_onTabChanged);
    _onTabChanged();
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed);
  }

  @override
  void dispose() {
    AppTabs.current.removeListener(_onTabChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  /// Back from the settings: try again by itself, no need to tap a button.
  void _onAppResumed() {
    if (_sentToSettings) {
      _sentToSettings = false;
      _load();
    }
  }

  void _openSettings() {
    _sentToSettings = true;
    LocationService.openSettings(_locationProblem!);
  }

  void _onTabChanged() {
    if (AppTabs.current.value == AppTabs.cinemas && !_started) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _started = true;
      _loading = true;
      _locationProblem = null;
      _serverError = false;
      _selectedIndex = null;
      _me = null; // shows the loading / error view instead of the old map
    });

    try {
      final position = await LocationService.getPosition();
      final cinemas = await CinemaService.getNearbyCinemas(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      setState(() {
        _me = LatLng(position.latitude, position.longitude);
        _cinemas = cinemas;
        _loading = false;
      });
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() {
        _locationProblem = e.problem;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _serverError = true;
        _loading = false;
      });
    }
  }

  /// Tap a tile or a pin: highlight it and move the map there.
  void _select(int index) {
    setState(() => _selectedIndex = index);
    final cinema = _cinemas[index];
    _mapController.move(LatLng(cinema.lat, cinema.lon), 15);
  }

  Future<void> _openDirections(Cinema cinema) async {
    final opened = await launchUrl(
      Uri.parse(cinema.directionsUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't open the maps app.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // phone sideways or wide tablet: map on the left, list on the right
          final wide = constraints.maxWidth > constraints.maxHeight;

          if (_me == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: _buildTitle(),
                ),
                Expanded(child: _buildStatus()),
              ],
            );
          }

          final map = CinemasMap(
            controller: _mapController,
            me: _me!,
            cinemas: _cinemas,
            selectedIndex: _selectedIndex,
            onCinemaTap: _select,
          );
          final list = CinemaList(
            cinemas: _cinemas,
            selectedIndex: _selectedIndex,
            onSelect: _select,
            onDirections: _openDirections,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          );

          if (wide) {
            return Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 0, 16),
                    child: map,
                  ),
                ),
                SizedBox(
                  width: min(400, constraints.maxWidth * 0.45),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                        child: _buildTitle(),
                      ),
                      Expanded(child: list),
                    ],
                  ),
                ),
              ],
            );
          }

          // phone: title, map on top, list under it
          final mapHeight = (constraints.maxHeight * 0.4).clamp(180.0, 400.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: _buildTitle(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(height: mapHeight, child: map),
              ),
              const SizedBox(height: 16),
              Expanded(child: list),
            ],
          );
        },
      ),
    );
  }

  /// "Cinemas near you" + refresh button.
  Widget _buildTitle() {
    return Row(
      children: [
        const Expanded(child: ScreenTitle(title: 'Cinemas near you')),
        if (_started && !_loading)
          RoundIconButton(
            icon: Icons.my_location_rounded,
            tooltip: 'Find again',
            onTap: _load,
            backgroundColor: AppColors.surface,
            iconColor: AppColors.teal,
          ),
      ],
    );
  }

  /// Loading, GPS problem or server problem.
  Widget _buildStatus() {
    if (_locationProblem != null) {
      return LocationProblemView(
        problem: _locationProblem!,
        onRetry: _load,
        onOpenSettings: _openSettings,
      );
    }
    if (_serverError) {
      return MessageView(
        icon: Icons.wifi_off_rounded,
        text: "Couldn't load the cinemas.\nCheck your internet and try again.",
        buttonText: 'Try again',
        onButtonTap: _load,
      );
    }
    // still loading
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.teal),
          const SizedBox(height: 16),
          Text('Finding cinemas near you...', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
