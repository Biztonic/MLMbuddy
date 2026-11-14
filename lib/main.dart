import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/theme/app_theme.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_company_commons_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/repositories/appointment_repository.dart';
import 'package:mlmbuddy/domain/repositories/company_commons_repository.dart';
import 'package:mlmbuddy/domain/repositories/contact_repository.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean architecture dependency injection
  final contactRepo = MockContactRepository();
  final commonsRepo = MockCompanyCommonsRepository();
  final appointmentRepo = MockAppointmentRepository();

  runApp(
    MlmBuddyApp(
      contactRepository: contactRepo,
      companyCommonsRepository: commonsRepo,
      appointmentRepository: appointmentRepo,
    ),
  );
}

class MlmBuddyApp extends StatefulWidget {
  final ContactRepository? contactRepository;
  final CompanyCommonsRepository? companyCommonsRepository;
  final AppointmentRepository? appointmentRepository;

  const MlmBuddyApp({
    super.key,
    this.contactRepository,
    this.companyCommonsRepository,
    this.appointmentRepository,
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

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ContactProvider(contactRepo)..loadContacts(),
        ),
        ChangeNotifierProvider(
          create: (_) => CompanyCommonsProvider(commonsRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => AppointmentProvider(appointmentRepo),
        ),
        ChangeNotifierProxyProvider<ContactProvider, OutreachProvider>(
          create: (ctx) => OutreachProvider(ctx.read<ContactProvider>()),
          update: (_, contactProv, outreachProv) =>
              (outreachProv ?? OutreachProvider(contactProv))..buildQueue(),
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
