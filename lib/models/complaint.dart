enum ComplaintStatus { pending, inProgress, solved }
enum ComplaintPriority { low, medium, high }

class Complaint {
  final String id;
  final String title;
  final String description;
  final String category;
  final String date;
  final ComplaintStatus status;
  final ComplaintPriority priority;

  Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.date,
    required this.status,
    required this.priority,
  });
}
