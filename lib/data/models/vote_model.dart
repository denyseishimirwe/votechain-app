class VoteModel {
  final String voteId;
  final String electionId;
  // candidateId: the Firestore doc ID of the chosen candidate in the
  // Candidates subcollection. Colombe's vote submission must write this field.
  final String candidateId;
  final String encryptedBallot;
  final String receiptHash;
  final DateTime timestamp;

  VoteModel({
    required this.voteId,
    required this.electionId,
    required this.candidateId,
    required this.encryptedBallot,
    required this.receiptHash,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'candidateId': candidateId,
      'encryptedBallot': encryptedBallot,
      'receiptHash': receiptHash,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory VoteModel.fromMap(String id, Map<String, dynamic> map) {
    return VoteModel(
      voteId: id,
      electionId: map['electionId'] ?? '',
      candidateId: map['candidateId'] ?? '',
      encryptedBallot: map['encryptedBallot'] ?? '',
      receiptHash: map['receiptHash'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
