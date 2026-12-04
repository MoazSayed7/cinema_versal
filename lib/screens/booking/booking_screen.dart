import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/booking.dart';
import '../../models/cinema.dart';
import '../../models/movie.dart';
import '../../models/seat_plan.dart';
import '../../models/showtime.dart';
import '../../services/cinema_service.dart';
import '../../services/db_helper.dart';
import '../../services/location_service.dart';
import '../../utils/date_text.dart';
import '../../widgets/max_width_box.dart';
import 'booking_success_screen.dart';
import 'widgets/booking_bottom_bar.dart';
import 'widgets/booking_header.dart';
import 'widgets/cinema_picker.dart';
import 'widgets/cinema_source_note.dart';
import 'widgets/day_picker.dart';
import 'widgets/screen_indicator.dart';
import 'widgets/seat_legend.dart';
import 'widgets/seat_map.dart';
import 'widgets/step_label.dart';
import 'widgets/time_picker.dart';

/// Booking: pick cinema -> day -> time -> seats, then save to SQLite.
class BookingScreen extends StatefulWidget {
  final Movie movie;

  const BookingScreen({super.key, required this.movie});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  /// How many cinemas to show as choices.
  static const int _maxCinemas = 6;

  late List<Cinema> _cinemas;
  bool _nearbyCinemas = false; // true = real cinemas found by GPS
  bool _findingCinemas = false;
  late final List<DateTime> _days = bookingDays(from: widget.movie.releaseDay);

  int _cinemaIndex = 0;
  int _dayIndex = 0;
  int? _timeIndex; // null = no time picked yet
  final Set<String> _selectedSeats = {};
  Set<String> _takenSeats = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (CinemaService.lastFound.isNotEmpty) {
      // the Cinemas tab already found them: reuse them
      _cinemas = CinemaService.lastFound.take(_maxCinemas).toList();
      _nearbyCinemas = true;
    } else {
      // start with the sample list, then look for real ones by GPS
      _cinemas = sampleCinemas;
      _findingCinemas = true;
      _findNearbyCinemas();
    }
    _pickFirstFreeTime();
    _loadTakenSeats();
  }

  /// GPS -> cinemas near the user. If it fails we keep the sample list.
  /// We never show the permission popup here (no explanation on this
  /// screen): we only use the location if it is already allowed.
  Future<void> _findNearbyCinemas() async {
    List<Cinema> found = [];
    try {
      final position = await LocationService.getPosition(askPermission: false);
      found = await CinemaService.getNearbyCinemas(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      // no location / no internet: keep the samples
    }
    if (!mounted) return;

    setState(() {
      _findingCinemas = false;
      if (found.isNotEmpty) {
        _cinemas = found.take(_maxCinemas).toList();
        _nearbyCinemas = true;
        _cinemaIndex = 0;
      }
    });
    if (found.isNotEmpty) _loadTakenSeats();
  }

  DateTime get _day => _days[_dayIndex];

  /// Selects the first show time that hasn't started yet.
  void _pickFirstFreeTime() {
    _timeIndex = null;
    for (int i = 0; i < showtimes.length; i++) {
      if (showtimes[i].isAvailableOn(_day)) {
        _timeIndex = i;
        return;
      }
    }
  }

  /// Taken seats = "other people" (fake) + seats this user already booked.
  Future<void> _loadTakenSeats() async {
    _selectedSeats.clear();
    if (_timeIndex == null) {
      _takenSeats = {};
      return;
    }

    // same show = same seed = same fake seats every time
    final seed =
        widget.movie.id + _cinemaIndex * 1000 + _dayIndex * 100 + _timeIndex!;
    final taken = SeatPlan.fakeTakenSeats(seed);

    try {
      final mine = await DbHelper.getBookedSeats(
        movieId: widget.movie.id,
        cinemaName: _cinemas[_cinemaIndex].name,
        date: DateText.forDb(_day),
        time: showtimes[_timeIndex!].label,
      );
      taken.addAll(mine);
    } catch (e) {
      // database not available: only the fake seats are taken
    }

    if (mounted) setState(() => _takenSeats = taken);
  }

  void _toggleSeat(String seat) {
    HapticFeedback.selectionClick(); // small "tick" vibration
    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats.remove(seat);
      } else {
        _selectedSeats.add(seat);
      }
    });
  }

  Future<void> _confirm() async {
    setState(() => _isSaving = true);

    // seats in order: A1, A2, B5...
    final seats = _selectedSeats.toList()..sort();
    final booking = Booking(
      movieId: widget.movie.id,
      movieTitle: widget.movie.title,
      posterPath: widget.movie.posterPath,
      cinemaName: _cinemas[_cinemaIndex].name,
      date: DateText.forDb(_day),
      time: showtimes[_timeIndex!].label,
      seats: seats,
    );

    try {
      final saved = await DbHelper.addBooking(booking);
      if (!mounted) return;
      // replace this screen, so "back" doesn't return to the seats
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookingSuccessScreen(booking: saved),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save the booking. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final seats = _selectedSeats.toList()..sort();

    return Scaffold(
      bottomNavigationBar: BookingBottomBar(
        seats: seats,
        isSaving: _isSaving,
        onConfirm: seats.isEmpty ? null : _confirm,
      ),
      body: SafeArea(
        child: MaxWidthBox(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              BookingHeader(movieTitle: widget.movie.title),
              const SizedBox(height: 24),

              const StepLabel('Cinema'),
              CinemaSourceNote(
                finding: _findingCinemas,
                nearby: _nearbyCinemas,
              ),
              CinemaPicker(
                cinemas: _cinemas,
                selectedIndex: _cinemaIndex,
                onSelected: (i) {
                  setState(() => _cinemaIndex = i);
                  _loadTakenSeats();
                },
              ),
              const SizedBox(height: 24),

              const StepLabel('Day'),
              DayPicker(
                days: _days,
                selectedIndex: _dayIndex,
                onSelected: (i) {
                  setState(() {
                    _dayIndex = i;
                    _pickFirstFreeTime();
                  });
                  _loadTakenSeats();
                },
              ),
              const SizedBox(height: 24),

              const StepLabel('Time'),
              TimePicker(
                day: _day,
                selectedIndex: _timeIndex,
                onSelected: (i) {
                  setState(() => _timeIndex = i);
                  _loadTakenSeats();
                },
              ),
              const SizedBox(height: 28),

              if (_timeIndex == null)
                const Text('No more shows today. Please pick another day.')
              else ...[
                const ScreenIndicator(),
                const SizedBox(height: 16),
                SeatMap(
                  takenSeats: _takenSeats,
                  selectedSeats: _selectedSeats,
                  onSeatTap: _toggleSeat,
                ),
                const SizedBox(height: 12),
                const SeatLegend(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
