class Job {
  final String id;
  final String type;
  final String title;
  final String description;
  final String pay;
  final String zone;
  final String employerId;
  final DateTime createdAt;

  Job({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.pay,
    required this.zone,
    required this.employerId,
    required this.createdAt,
  });
}
