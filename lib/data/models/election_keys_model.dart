class ElectionKeysModel {
  final String electionId;
  final String privateKey;

  ElectionKeysModel({
    required this.electionId,
    required this.privateKey,
  });

  Map<String, dynamic> toMap() {
    return {
      'privateKey': privateKey,
    };
  }

  factory ElectionKeysModel.fromMap(String id, Map<String, dynamic> map) {
    return ElectionKeysModel(
      electionId: id,
      privateKey: map['privateKey'] ?? '',
    );
  }
}