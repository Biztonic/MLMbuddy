enum WarmthLevel { hot, warm, cold }

enum PipelineStage { share, followUp, convert, repurchase }

enum FocusArea { product, business }

class ContactLead {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String companyId;
  final WarmthLevel warmth;
  final PipelineStage stage;
  final FocusArea focus;
  final String notes;
  final DateTime? lastContactedAt;
  final DateTime? nextActionDue;
  final DateTime? repurchaseDueDate;
  final bool isCustomer;
  final bool isDownline;

  const ContactLead({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.companyId,
    required this.warmth,
    required this.stage,
    required this.focus,
    this.notes = '',
    this.lastContactedAt,
    this.nextActionDue,
    this.repurchaseDueDate,
    this.isCustomer = false,
    this.isDownline = false,
  });

  ContactLead copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? companyId,
    WarmthLevel? warmth,
    PipelineStage? stage,
    FocusArea? focus,
    String? notes,
    DateTime? lastContactedAt,
    DateTime? nextActionDue,
    DateTime? repurchaseDueDate,
    bool? isCustomer,
    bool? isDownline,
  }) {
    return ContactLead(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      companyId: companyId ?? this.companyId,
      warmth: warmth ?? this.warmth,
      stage: stage ?? this.stage,
      focus: focus ?? this.focus,
      notes: notes ?? this.notes,
      lastContactedAt: lastContactedAt ?? this.lastContactedAt,
      nextActionDue: nextActionDue ?? this.nextActionDue,
      repurchaseDueDate: repurchaseDueDate ?? this.repurchaseDueDate,
      isCustomer: isCustomer ?? this.isCustomer,
      isDownline: isDownline ?? this.isDownline,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'companyId': companyId,
      'warmth': warmth.name,
      'stage': stage.name,
      'focus': focus.name,
      'notes': notes,
      'lastContactedAt': lastContactedAt?.toIso8601String(),
      'nextActionDue': nextActionDue?.toIso8601String(),
      'repurchaseDueDate': repurchaseDueDate?.toIso8601String(),
      'isCustomer': isCustomer,
      'isDownline': isDownline,
    };
  }

  factory ContactLead.fromMap(Map<String, dynamic> map) {
    return ContactLead(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      companyId: map['companyId'] as String? ?? 'herbalife',
      warmth: WarmthLevel.values.firstWhere(
        (e) => e.name == map['warmth'],
        orElse: () => WarmthLevel.warm,
      ),
      stage: PipelineStage.values.firstWhere(
        (e) => e.name == map['stage'],
        orElse: () => PipelineStage.share,
      ),
      focus: FocusArea.values.firstWhere(
        (e) => e.name == map['focus'],
        orElse: () => FocusArea.product,
      ),
      notes: map['notes'] as String? ?? '',
      lastContactedAt: map['lastContactedAt'] != null
          ? DateTime.parse(map['lastContactedAt'] as String)
          : null,
      nextActionDue: map['nextActionDue'] != null
          ? DateTime.parse(map['nextActionDue'] as String)
          : null,
      repurchaseDueDate: map['repurchaseDueDate'] != null
          ? DateTime.parse(map['repurchaseDueDate'] as String)
          : null,
      isCustomer: map['isCustomer'] as bool? ?? false,
      isDownline: map['isDownline'] as bool? ?? false,
    );
  }
}
