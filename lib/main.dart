import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/theme/app_theme.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_company_commons_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/domain/repositories/appointment_repository.dart';
import 'package:mlmbuddy/domain/repositories/company_commons_repository.dart';
import 'package:mlmbuddy/domain/repositories/contact_repository.dart';
import 'package:mlmbuddy/domain/repositories/social_content_repository.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean architecture dependency injection
  final contactRepo = MockContactRepository();
  final commonsRepo = MockCompanyCommonsRepository();
  final appointmentRepo = MockAppointmentRepository();
  final socialRepo = MockSocialContentRepository();

  runApp(
    MlmBuddyApp(
      contactRepository: contactRepo,
      companyCommonsRepository: commonsRepo,
      appointmentRepository: appointmentRepo,
      socialContentRepository: socialRepo,
    ),
  );
}

class MlmBuddyApp extends StatefulWidget {
  final ContactRepository? contactRepository;
  final CompanyCommonsRepository? companyCommonsRepository;
  final AppointmentRepository? appointmentRepository;
  final SocialContentRepository? socialContentRepository;

  const MlmBuddyApp({
    super.key,
    this.contactRepository,
    this.companyCommonsRepository,
    this.appointmentRepository,
    this.socialContentRepository,
  });

  @override
  State<MlmBuddyApp> createState() => _MlmBuddyAppState();
}

class _MlmBuddyAppState extends State<MlmBuddyApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    final contactRepo = widget.contactRepository ?? MockContactRepository();
    final commonsRepo = widget.companyCommonsRepository ?? MockCompanyCommonsRepository();
    final appointmentRepo = widget.appointmentRepository ?? MockAppointmentRepository();
    final socialRepo = widget.socialContentRepository ?? MockSocialContentRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ContactProvider(contactRepo)..loadContacts(),
        ),
        ChangeNotifierProvider(
          create: (_) => CompanyCommonsProvider(commonsRepo),
        ),
        ChangeNotifierProxyProvider<ContactProvider, AppointmentProvider>(
          create: (ctx) {
            final contactProv = ctx.read<ContactProvider>();
            return AppointmentProvider(
              appointmentRepo,
              onAppointmentBooked: (apt) async {
                await contactProv.captureInboundBookingLead(
                  name: apt.clientName,
                  phone: apt.clientPhone,
                  email: apt.clientEmail,
                  notes: 'Inbound booking: ${apt.notes}',
                  slotTime: apt.scheduledAt,
                );
              },
            );
          },
          update: (_, contactProv, aptProv) {
            return aptProv ??
                AppointmentProvider(
                  appointmentRepo,
                  onAppointmentBooked: (apt) async {
                    await contactProv.captureInboundBookingLead(
                      name: apt.clientName,
                      phone: apt.clientPhone,
                      email: apt.clientEmail,
                      notes: 'Inbound booking: ${apt.notes}',
                      slotTime: apt.scheduledAt,
                    );
                  },
                );
          },
        ),
        ChangeNotifierProxyProvider<ContactProvider, OutreachProvider>(
          create: (ctx) => OutreachProvider(ctx.read<ContactProvider>()),
          update: (_, contactProv, outreachProv) =>
              (outreachProv ?? OutreachProvider(contactProv))..buildQueue(),
        ),
        ChangeNotifierProvider(
          create: (_) => SocialContentProvider(socialRepo)..loadPosts('herbalife'),
        ),
      ],
      child: MaterialApp(
        title: 'MLM Buddy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: HomeShell(
          isDarkMode: _isDarkMode,
          onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
        ),
      ),
    );
  }
}
