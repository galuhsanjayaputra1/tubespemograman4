class Voting {
  final int id;
  final String title;
  final String? description;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? userVoted;
  final int? totalVotes;
  final List<VotingOption>? options;
  final List<String>? allowedCategories;

  Voting({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.startDate,
    this.endDate,
    this.userVoted,
    this.totalVotes,
    this.options,
    this.allowedCategories,
  });

  factory Voting.fromJson(Map<String, dynamic> json) {
    return Voting(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      startDate: json['start_date'] != null 
          ? DateTime.parse(json['start_date']) 
          : null,
      endDate: json['end_date'] != null 
          ? DateTime.parse(json['end_date']) 
          : null,
      userVoted: json['user_voted'],
      totalVotes: json['total_votes'],
      options: json['options'] != null
          ? (json['options'] as List)
              .map((opt) => VotingOption.fromJson(opt))
              .toList()
          : null,
      allowedCategories: json['allowed_categories'] != null
          ? List<String>.from(json['allowed_categories'])
          : null,
    );
  }

  bool get isOpen => status == 'open';
  bool get isClosed => status == 'closed';
  bool get hasVoted => userVoted != null && userVoted! > 0;
}

class VotingOption {
  final int id;
  final int votingId;
  final String optionName;
  final String? imageUrl;
  final int? voteCount;

  VotingOption({
    required this.id,
    required this.votingId,
    required this.optionName,
    this.imageUrl,
    this.voteCount,
  });

  factory VotingOption.fromJson(Map<String, dynamic> json) {
    // Parse numeric fields defensively
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return VotingOption(
      id: parseInt(json['id']),
      votingId: parseInt(json['voting_id'] ?? json['votingId']),
      optionName: json['option_name'] ?? json['optionName'] ?? '',
      imageUrl: json['image_url'] ?? json['imageUrl'],
      voteCount: parseInt(json['vote_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'option_name': optionName,
      'image_url': imageUrl,
    };
  }
}
