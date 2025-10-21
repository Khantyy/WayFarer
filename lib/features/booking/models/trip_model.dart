class Trip {
  final String id;
  final String origin;
  final String destination;
  final DateTime date;
  final int seatingCapacity;
  final double fare;
  final String status; // 'scheduled', 'ongoing', 'completed', 'cancelled'
  final List<String> bookedSeats;

  Trip({
    required this.id,
    required this.origin,
    required this.destination,
    required this.date,
    required this.seatingCapacity,
    required this.fare,
    required this.status,
    required this.bookedSeats,
  });
}