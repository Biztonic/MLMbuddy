class CompanyMeeting {
  final String id;
  final String companyId;
  final String title;
  final String speaker;
  final String role;
  final DateTime dateTime;
  final String platform; // "Zoom", "YouTube Live", "Google Meet"
  final String meetingUrl;
  final String description;
  final bool isLive;

  const CompanyMeeting({
    required this.id,
    required this.companyId,
    required this.title,
    required this.speaker,
    required this.role,
    required this.dateTime,
    required this.platform,
    required this.meetingUrl,
    required this.description,
    this.isLive = false,
  });
}
