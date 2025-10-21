import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../services/bus_service.dart';
import '../../data/models/bus_model.dart';

class BusProvider with ChangeNotifier {
  late final BusService _busService;
  
  List<BusModel> _buses = [];
  bool _isLoading = false;
  String? _error;

  BusProvider() {
    _initializeBusService();
  }

  void _initializeBusService() {
    final busBox = Hive.box<BusModel>('buses');
    _busService = BusService(busBox: busBox);
    loadBuses();
  }

  List<BusModel> get buses => _buses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<BusModel> get parkedBuses => _buses.where((bus) => bus.status == BusStatus.parked).toList();
  List<BusModel> get onRouteBuses => _buses.where((bus) => bus.status == BusStatus.onRoute).toList();
  List<BusModel> get maintenanceBuses => _buses.where((bus) => bus.status == BusStatus.maintenance).toList();

  Future<void> loadBuses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _buses = _busService.getAllBuses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBus({
    required String driverName,
    required String driverLicense,
    required int seatCapacity,
    required String busModel,
    required int year,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _busService.addBus(
        driverName: driverName,
        driverLicense: driverLicense,
        seatCapacity: seatCapacity,
        busModel: busModel,
        year: year,
      );
      await loadBuses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBusStatus(String busId, BusStatus status, {String? route}) async {
    try {
      await _busService.updateBusStatus(busId, status, route: route);
      await loadBuses();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addRevenue(String busId, double amount) async {
    try {
      await _busService.addRevenue(busId, amount);
      await loadBuses();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Map<String, dynamic> getBusStatistics() {
    return _busService.getBusStatistics();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}