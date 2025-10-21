import 'package:hive/hive.dart';
import '../../data/models/bus_model.dart';

class BusService {
  final Box<BusModel> _busBox;

  BusService({required Box<BusModel> busBox}) : _busBox = busBox;

  // Generate Liberian license plate format: ABC-123
  String generateLiberianLicensePlate() {
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final numbers = '0123456789';
    
    String plate = '';
    // 3 letters
    for (int i = 0; i < 3; i++) {
      plate += letters[(DateTime.now().millisecondsSinceEpoch + i) % letters.length];
    }
    plate += '-';
    // 3 numbers
    for (int i = 0; i < 3; i++) {
      plate += numbers[(DateTime.now().millisecondsSinceEpoch + i) % numbers.length];
    }
    
    return plate;
  }

  Future<String> addBus({
    required String driverName,
    required String driverLicense,
    required int seatCapacity,
    required String busModel,
    required int year,
  }) async {
    final busId = 'BUS${DateTime.now().millisecondsSinceEpoch}';
    final licensePlate = generateLiberianLicensePlate();
    
    final bus = BusModel(
      id: busId,
      licensePlate: licensePlate,
      driverName: driverName,
      driverLicense: driverLicense,
      seatCapacity: seatCapacity,
      status: BusStatus.parked,
      lastMaintenance: DateTime.now(),
      busModel: busModel,
      year: year,
    );

    await _busBox.put(busId, bus);
    return busId;
  }

  List<BusModel> getAllBuses() {
    return _busBox.values.toList();
  }

  List<BusModel> getBusesByStatus(BusStatus status) {
    return _busBox.values.where((bus) => bus.status == status).toList();
  }

  BusModel? getBus(String busId) {
    return _busBox.get(busId);
  }

  Future<void> updateBusStatus(String busId, BusStatus status, {String? route}) async {
    final bus = _busBox.get(busId);
    if (bus != null) {
      final updatedBus = bus.copyWith(
        status: status,
        currentRoute: route,
      );
      await _busBox.put(busId, updatedBus);
    }
  }

  Future<void> addRevenue(String busId, double amount) async {
    final bus = _busBox.get(busId);
    if (bus != null) {
      final updatedBus = bus.copyWith(
        totalRevenue: bus.totalRevenue + amount,
        totalBookings: bus.totalBookings + 1,
      );
      await _busBox.put(busId, updatedBus);
    }
  }

  Future<void> updateDriver(String busId, String driverName, String driverLicense) async {
    final bus = _busBox.get(busId);
    if (bus != null) {
      final updatedBus = bus.copyWith(
        driverName: driverName,
        driverLicense: driverLicense,
      );
      await _busBox.put(busId, updatedBus);
    }
  }

  Map<String, dynamic> getBusStatistics() {
    final buses = getAllBuses();
    final totalRevenue = buses.fold<double>(0, (sum, bus) => sum + bus.totalRevenue);
    final totalBookings = buses.fold<int>(0, (sum, bus) => sum + bus.totalBookings);
    
    return {
      'totalBuses': buses.length,
      'parkedBuses': getBusesByStatus(BusStatus.parked).length,
      'onRouteBuses': getBusesByStatus(BusStatus.onRoute).length,
      'maintenanceBuses': getBusesByStatus(BusStatus.maintenance).length,
      'totalRevenue': totalRevenue,
      'totalBookings': totalBookings,
    };
  }

  Future<void> deleteBus(String busId) async {
    await _busBox.delete(busId);
  }
}