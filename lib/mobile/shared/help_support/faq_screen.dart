import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/services.dart';
import 'help_support_screen.dart';

/// A titled group of FAQ entries (e.g. "Frequently Asked Questions",
/// "Troubleshooting").
class _FaqSection {
  final String heading;
  final IconData icon;
  final List<HelpEntry> entries;
  const _FaqSection(this.heading, this.icon, this.entries);
}

/// Searchable FAQ. Trainees/cadets see the content of the Student User
/// Manual (sections 6–8); officers see officer questions.
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _query = '';

  List<_FaqSection> get _sections {
    final session = Session.instance;
    final program = session.program;
    final trainee = program == 'ROTC' ? 'cadet' : 'student';
    return session.isStaff ? _officerFaq(program, trainee) : _traineeFaq(program);
  }

  bool _matches(HelpEntry e, String q) =>
      q.isEmpty ||
      e.title.toLowerCase().contains(q) ||
      e.lines.any((l) => l.toLowerCase().contains(q));

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final sections = [
      for (final s in _sections)
        _FaqSection(s.heading, s.icon, s.entries.where((e) => _matches(e, q)).toList()),
    ].where((s) => s.entries.isNotEmpty).toList();

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppColors.radiusSm),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: helpAppBar(context, 'FAQs'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search questions or error messages',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                isDense: true,
                filled: true,
                fillColor: AppColors.grey50,
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: const BorderSide(color: AppColors.primaryMaroon),
                ),
              ),
            ),
          ),
          Expanded(
            child: sections.isEmpty
                ? const Center(
                    child: Text(
                      'No matching questions.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      for (final s in sections) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 10),
                          child: Text(
                            s.heading,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryMaroon,
                            ),
                          ),
                        ),
                        for (final e in s.entries) HelpEntryTile(entry: e, icon: s.icon),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Students / cadets — from the iNSync Student User Manual, sections 6, 7, 8.
// ---------------------------------------------------------------------------
List<_FaqSection> _traineeFaq(String program) => [
      const _FaqSection('Frequently Asked Questions', Icons.help_outline, [
        HelpEntry('I forgot my password. What should I do?', [
          'Tap Forgot Password? on the login screen and enter your Student ID or email. A 6-digit reset code is emailed to you automatically; enter it with your new password and tap RESET PASSWORD.',
        ]),
        HelpEntry('Why are my details "not recognized" when I register?', [
          'Your Student ID, full name and program must match the official NSTP masterlist. Check them against your COR, then ask the NSTP admin if it still fails.',
        ]),
        HelpEntry('The QR code won\'t scan. What now?', [
          'Allow the camera for iNSync in your phone Settings, or tap "Can\'t scan? Enter code manually" and type the code shown by your officer.',
        ]),
        HelpEntry('I scanned the QR, but my attendance didn\'t appear. Why?', [
          'Attendance is saved only after you type the 6-digit code sent to your email and tap Verify. Wait for the "Attendance Recorded!" message.',
        ]),
        HelpEntry('I was marked Absent by mistake. What can I do?', [
          'Open the Attendance tab, tap the Absent record, then tap Contest this absence. Write your reason, attach proof (optional) and tap Submit for Review.',
        ]),
        HelpEntry('What happens when my absences reach the limit?', [
          'A warning appears on Home when your counted absences near the limit. At the limit, some features lock (including scanning attendance). See your NSTP officer.',
        ]),
        HelpEntry('Can I change my submission?', [
          'Yes, before the due date: open the activity, tap Unsubmit, attach the new file, then tap Turn In.',
        ]),
        HelpEntry('Where is my final grade?', [
          'The app shows each activity\'s score and feedback. Ask your officer or admin for your final grade.',
        ]),
        HelpEntry('How do I get my NSTP certificate?', [
          'Open Menu → Certificate Request → Request a Certificate, type the purpose (optional) and tap Submit Request. When it is Approved, tap Download Certificate.',
        ]),
      ]),
      const _FaqSection('Troubleshooting', Icons.build_circle_outlined, [
        HelpEntry('"Incorrect ID/email or password."', [
          'Check your typing, or use Forgot Password? on the login screen.',
        ]),
        HelpEntry('"You are not in the list of enrolled student in NSTP..."', [
          'Check your Student ID against your COR, then contact the NSTP admin.',
        ]),
        HelpEntry('"The name/program ... does not match the official student record."', [
          'Enter it exactly as written on your COR.',
        ]),
        HelpEntry('"Please use your official MARSU email address..."', [
          'Use your @marsu.edu.ph email.',
        ]),
        HelpEntry('"ROTC is not offered at [campus]..."', [
          'Register through CWTS instead.',
        ]),
        HelpEntry('The camera will not open', [
          'Allow the camera in your phone Settings, or use "Can\'t scan? Enter code manually".',
        ]),
        HelpEntry('No email code arrives', [
          'Check your Spam folder. Wait a minute and try again.',
        ]),
        HelpEntry('"Feature Locked" / "Access Restricted"', [
          'You reached the absence limit. See your officer.',
        ]),
        HelpEntry('I cannot turn in my work', [
          'The due date has passed. Use private comments on the activity to contact your officer.',
        ]),
      ]),
      const _FaqSection('Security Reminders', Icons.shield_outlined, [
        HelpEntry('Keeping your account safe', [
          'Keep your password private. Never share it.',
          'Never share a verification, reset, or attendance code.',
          'Use only your own account, and log out after use — especially on shared devices.',
          'Use a strong password: 8+ characters with uppercase, lowercase, a number and a symbol.',
          'Scan only QR codes shown by your officer.',
          'If you see an unknown logged-in device, log out all devices and change your password.',
          'Hide passwords and codes before sharing a screenshot of an error.',
        ]),
      ]),
    ];

// ---------------------------------------------------------------------------
// Officers
// ---------------------------------------------------------------------------
List<_FaqSection> _officerFaq(String program, String trainee) {
  final plural = program == 'ROTC' ? 'Cadets' : 'Students';
  return [
    _FaqSection('Frequently Asked Questions', Icons.help_outline, [
      HelpEntry('How do I take attendance?', [
        'Go to the Attendance tab and generate a QR code for the session. Your ${trainee}s scan it from their app and confirm with a code sent to their email.',
        'You can also generate a check-out QR, or record attendance manually for ${trainee}s who cannot scan.',
      ]),
      HelpEntry('How do I review attendance contests?', [
        'In the Attendance tab, open the contests list. Open a contest to view the reason and proof, then approve or reject it.',
      ]),
      HelpEntry('How do I view or manage my ${trainee}s?', [
        'Use the $plural tab on the bottom bar, or "Manage $plural" in the side menu, to search the list and open a $trainee\'s profile, attendance and submissions.',
      ]),
      HelpEntry('How do I post activities and modules?', [
        'Use the Activities tab to create an activity, and the Modules tab to add a module. Your ${trainee}s see them right away in their app.',
      ]),
      HelpEntry('How do I grade submissions?', [
        'Open the activity, view the list of submissions, then open a $trainee\'s submission to give a rubric score and feedback.',
      ]),
      HelpEntry('How do I review uploaded documents?', [
        'Open the side menu and tap Document Review. Open a document to approve it or return it to the $trainee with a remark.',
      ]),
      const HelpEntry('Why can\'t I see some officer features?', [
        'Features depend on your assigned position. For example, an Attendance Officer only has access to attendance tools. Ask your administrator if you need more access.',
      ]),
      const HelpEntry('I forgot my password. How do I reset it?', [
        'On the officer login screen tap "Forgot Password?" and enter your ID or email. A 6-digit reset code is emailed to you; enter it with your new password.',
      ]),
    ]),
  ];
}
