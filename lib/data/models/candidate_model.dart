class CandidateModel {
  final String candidateId;
  final String electionId;
  final String name;
  final String photoUrl;
  final String manifesto;

  CandidateModel({
    required this.candidateId,
    required this.electionId,
    required this.name,
    required this.photoUrl,
    required this.manifesto,
  });

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'name': name,
      'photoUrl': photoUrl,
      'manifesto': manifesto,
    };
  }

  factory CandidateModel.fromMap(String id, Map<String, dynamic> map) {
    return CandidateModel(
      candidateId: id,
      electionId: map['electionId'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      manifesto: map['manifesto'] ?? '',
    );
  }
}
