
import 'package:flutter/material.dart';
import '../services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> createBooking({
    required String clientId,
    required String professionalId,
    required String serviceId,
    required DateTime date,
    required String time,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.createBooking(
        clientId: clientId,
        professionalId: professionalId,
        serviceId: serviceId,
        date: date,
        time: time,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _bookingService.cancelBooking(bookingId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
