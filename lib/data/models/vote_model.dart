class VoteModel {
  final String voteId;
  final String electionId;
  final String encryptedBallot;
  final String receiptHash;
  final DateTime timestamp;

  VoteModel({
    required this.voteId,
    required this.electionId,
    required this.encryptedBallot,
    required this.receiptHash,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'encryptedBallot': encryptedBallot,
      'receiptHash': receiptHash,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory VoteModel.fromMap(String id, Map<String, dynamic> map) {
    return VoteModel(
      voteId: id,
      electionId: map['electionId'] ?? '',
      encryptedBallot: map['encryptedBallot'] ?? '',
      receiptHash: map['receiptHash'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}