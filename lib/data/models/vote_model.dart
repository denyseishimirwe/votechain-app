class VoteModel {
  final String voteId;
  final String electionId;

  /// Firestore document ID of the chosen candidate in
  /// `Elections/{electionId}/Candidates/{candidateId}`.
  /// Results tallies votes by this field — do not store the candidate name.
  final String candidateId;

  /// Firebase Auth uid of the voter who cast this ballot.
  /// Required by Firestore security rules on create.
  final String voterId;

  /// Reduced-scope stand-in for an encrypted ballot (SHA-256 hash string).
  final String encryptedBallot;

  /// SHA-256 receipt shown to the voter after a successful cast.
  final String receiptHash;

  final DateTime timestamp;

  VoteModel({
    required this.voteId,
    required this.electionId,
    required this.candidateId,
    required this.voterId,
    required this.encryptedBallot,
    required this.receiptHash,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'candidateId': candidateId,
      'voterId': voterId,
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
      voterId: map['voterId'] ?? '',
      encryptedBallot: map['encryptedBallot'] ?? '',
      receiptHash: map['receiptHash'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
