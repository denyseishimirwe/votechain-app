class ElectionModel {
  final String electionId;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // 'draft', 'live', or 'closed'
  final String ballotType; // 'single' or 'ranked'
  final String publicKeyRSA;
  final String createdByAdminId;

  ElectionModel({
    required this.electionId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.ballotType,
    required this.publicKeyRSA,
    required this.createdByAdminId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status,
      'ballotType': ballotType,
      'publicKeyRSA': publicKeyRSA,
      'createdByAdminId': createdByAdminId,
    };
  }

  factory ElectionModel.fromMap(String id, Map<String, dynamic> map) {
    return ElectionModel(
      electionId: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      status: map['status'] ?? 'draft',
      ballotType: map['ballotType'] ?? 'single',
      publicKeyRSA: map['publicKeyRSA'] ?? '',
      createdByAdminId: map['createdByAdminId'] ?? '',
    );
  }
}
