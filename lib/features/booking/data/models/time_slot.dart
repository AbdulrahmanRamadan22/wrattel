class TimeSlot {
  final int id;
  final String startTime;
  final String endTime;
  final bool isBooked;

  const TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isBooked,
  });
}
