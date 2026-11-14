class CompanyOffer {
  final String id;
  final String companyId;
  final String title;
  final String description;
  final String discountTag;
  final String imageUrl;
  final DateTime validUntil;
  final int shareCount;
  final String suggestedScript;

  const CompanyOffer({
    required this.id,
    required this.companyId,
    required this.title,
    required this.description,
    required this.discountTag,
    required this.imageUrl,
    required this.validUntil,
    this.shareCount = 0,
    required this.suggestedScript,
  });

  CompanyOffer copyWith({
    String? id,
    String? companyId,
    String? title,
    String? description,
    String? discountTag,
    String? imageUrl,
    DateTime? validUntil,
    int? shareCount,
    String? suggestedScript,
  }) {
    return CompanyOffer(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      title: title ?? this.title,
      description: description ?? this.description,
      discountTag: discountTag ?? this.discountTag,
      imageUrl: imageUrl ?? this.imageUrl,
      validUntil: validUntil ?? this.validUntil,
      shareCount: shareCount ?? this.shareCount,
      suggestedScript: suggestedScript ?? this.suggestedScript,
    );
  }
}
