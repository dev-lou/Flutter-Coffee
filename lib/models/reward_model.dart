class RewardModel {
  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final String type;
  final bool isAvailable;
  final String imageUrl;

  RewardModel({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.type,
    this.isAvailable = true,
    this.imageUrl = '',
  });

  factory RewardModel.fromMap(Map<String, dynamic> map) {
    return RewardModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      pointsCost: map['pointsCost'] ?? 0,
      type: map['type'] ?? 'free_drink',
      isAvailable: map['isAvailable'] ?? true,
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'pointsCost': pointsCost,
      'type': type,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
    };
  }
}

class UserRewardModel {
  final String id;
  final String userId;
  final String rewardId;
  final DateTime redeemedAt;
  final bool isUsed;

  UserRewardModel({
    required this.id,
    required this.userId,
    required this.rewardId,
    DateTime? redeemedAt,
    this.isUsed = false,
  }) : redeemedAt = redeemedAt ?? DateTime.now();

  factory UserRewardModel.fromMap(Map<String, dynamic> map, String docId) {
    return UserRewardModel(
      id: docId,
      userId: map['userId'] ?? '',
      rewardId: map['rewardId'] ?? '',
      redeemedAt: map['redeemedAt'] != null 
          ? DateTime.parse(map['redeemedAt'] as String) 
          : DateTime.now(),
      isUsed: map['isUsed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'rewardId': rewardId,
      'redeemedAt': redeemedAt.toIso8601String(),
      'isUsed': isUsed,
    };
  }
}
