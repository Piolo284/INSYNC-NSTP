import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/services.dart';
import 'help_support_screen.dart';

/// Step-by-step guide to the app's main features, per role.
class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Session.instance;
    final program = session.program;
    final trainee = program == 'ROTC' ? 'cadet' : 'student';
    final topics =
        session.isStaff ? _officerGuide(trainee) : _traineeGuide(program == 'ROTC');

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: helpAppBar(context, 'User Guide'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            session.isStaff
                ? 'Getting started as a $program officer'
                : 'Getting started with the $program Portal',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryMaroon,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap a topic to see the steps.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final t in topics) HelpEntryTile(entry: t.entry, icon: t.icon),
        ],
      ),
    );
  }
}

class _Topic {
  final IconData icon;
  final HelpEntry entry;
  const _Topic(this.icon, this.entry);
}

/// Follows the iNSync Student User Manual, sections 4.4–5.10.
List<_Topic> _traineeGuide(bool isRotc) => [
      const _Topic(
        Icons.dashboard_outlined,
        HelpEntry('Your Home screen, navigation and log out', [
          'Menu (top left): your account pages and Logout.',
          'Bell (top right): your notifications.',
          'Overview: your attendance counts and pending tasks. Tap Proceed on a pending item to open it.',
          'Bottom bar: Home, Attendance, Scan QR, Announcement, Activities.',
          'To log out, open the Menu, tap Logout, then confirm.',
        ]),
      ),
      const _Topic(
        Icons.qr_code_scanner,
        HelpEntry('Scan attendance', [
          'Tap Scan QR on the bottom bar. Allow the camera if asked.',
          'Point the camera at the officer\'s QR code.',
          'Camera not working? Tap "Can\'t scan? Enter code manually" and type the code.',
          'Type the 6-digit code sent to your email, then tap Verify.',
          'Wait for "Attendance Recorded!" — attendance is saved only after you enter the emailed code.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.event_available_outlined,
        HelpEntry('View your attendance and contest an absence', [
          'Tap Attendance on the bottom bar. Check your summary and attendance rate.',
          'Use the filter: All, Present, Late, Absent, Excused. Your history is listed newest first.',
          'Tap an Absent record, then Contest this absence.',
          'Write your reason and attach proof (optional).',
          'Tap Submit for Review.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.warning_amber_rounded,
        HelpEntry('Attendance warning', [
          'A warning appears on Home when your counted absences near the limit.',
          'At the absence limit, some features lock — including scanning attendance. See your NSTP officer.',
        ]),
      ),
      const _Topic(
        Icons.menu_book_outlined,
        HelpEntry('Study a module', [
          'Tap Activities on the bottom bar, then the Modules tab.',
          'Tap a module.',
          'Read the description and instructions.',
          'Open the attachment, if any.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.assignment_turned_in_outlined,
        HelpEntry('Turn in assignments and quizzes', [
          'Tap Activities on the bottom bar, then the Activities tab.',
          'Tap a To Do item and read the instructions and rubric.',
          'Scroll down to My Submission and tap to attach your file.',
          'Add a note or a private comment to your officer (optional).',
          'Tap Turn In. You will see "Submission turned in."',
          'After grading, open the item again to see your score and the officer\'s feedback.',
          'Need to change it? Before the due date, tap Unsubmit, attach the new file, then Turn In.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.campaign_outlined,
        HelpEntry('Read announcements and upcoming activities', [
          'Tap Announcement on the bottom bar.',
          'Tap an announcement to read its date, time, location and details. Pinned ones are on top.',
          'On Home, scroll to Upcoming Activities for dates and places.',
          'Linked announcements open the related module, quiz or activity.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.notifications_outlined,
        HelpEntry('Manage notifications', [
          'Tap the bell on Home to read your notifications. Tap Mark all read to clear them.',
          'Open Menu → Notification Setting.',
          'Turn each notification type on or off.',
          'Turn email notifications on or off.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.person_outline,
        HelpEntry('Update your profile', [
          'Open Menu → Personal Information.',
          'Tap Change Photo to update your picture.',
          'Scroll down and tap the pencil to edit your contact, address and emergency contact.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.folder_outlined,
        HelpEntry('Upload documents', [
          'Open Menu → Documents and check the status of each document.',
          'Tap Upload New Document.',
          'Pick the document type and file (JPG, PNG or PDF), then tap Confirm Upload.',
          'The document shows Pending until it is reviewed.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.workspace_premium_outlined,
        HelpEntry('Request a certificate', [
          'Open Menu → Certificate Request → Request a Certificate.',
          'Type the purpose (optional).',
          'Tap Submit Request.',
          'When the request is Approved, tap Download Certificate.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.lock_outline,
        HelpEntry('Account and security', [
          'Open Menu → Account & Security.',
          'Change password — a code is sent to your email.',
          'Change email — a code is sent to the new email.',
          'Turn two-factor login on or off. When on, you enter a 6-digit code from your email each time you log in.',
          'Tap Login Devices to see where you are logged in. Tap Logout All Devices if you see a device you do not know.',
        ], numbered: true),
      ),
      const _Topic(
        Icons.lock_reset,
        HelpEntry('Reset a forgotten password', [
          'On the login screen, tap Forgot Password?',
          'Enter your Student ID or email and tap SEND RESET CODE.',
          'Type the 6-digit code from your email.',
          'Enter and confirm your new password, then tap RESET PASSWORD.',
        ], numbered: true),
      ),
      if (isRotc)
        const _Topic(
          Icons.accessible_outlined,
          HelpEntry('Inclusive Learning Section (ROTC cadets)', [
            'For cadets registered as PWD or with a medical condition, Home shows your Inclusive Learning section.',
            'Check your assigned Inclusive Learning Section Officer.',
            'Check your attendance.',
            'Open your section\'s upcoming activities — these replace field training.',
          ], numbered: true),
        ),
    ];

List<_Topic> _officerGuide(String trainee) => [
      const _Topic(
        Icons.dashboard_outlined,
        HelpEntry('Navigating the app', [
          'Home shows an overview of your class: attendance, activities and announcements.',
          'The list tab shows the trainees you handle.',
          'Attendance is where you generate QR codes, take manual attendance and review contests.',
          'Activities and Modules are where you post work and grade submissions.',
          'Tap the menu icon at the top for your profile, document review and settings.',
        ]),
      ),
      HelpEntry('Taking attendance with a QR code', [
        'Open the Attendance tab and choose to generate a QR code.',
        'Set the session details, then tap Generate QR Code.',
        'Display the QR so your ${trainee}s can scan it from their app.',
        'Open the attendance list to see who has checked in; use manual attendance for anyone who cannot scan.',
      ], numbered: true)
          .asTopic(Icons.qr_code_2),
      HelpEntry('Reviewing attendance contests', [
        'Open the Attendance tab and go to the contests list.',
        'Open a contest to read the reason and view the proof.',
        'Approve or reject it; the $trainee\'s record updates automatically.',
      ], numbered: true)
          .asTopic(Icons.gavel_outlined),
      HelpEntry('Posting activities and modules', [
        'Open the Activities or Modules tab and tap the add button.',
        'Fill in the title, instructions and deadline, and attach files if needed.',
        'Publish it; your ${trainee}s are notified.',
      ], numbered: true)
          .asTopic(Icons.post_add_outlined),
      HelpEntry('Grading submissions', [
        'Open an activity or module and view its submissions.',
        'Open a $trainee\'s submission to view the attached work.',
        'Enter the grade and feedback, then save.',
      ], numbered: true)
          .asTopic(Icons.grading_outlined),
      HelpEntry('Reviewing documents', [
        'Open the side menu and tap Document Review.',
        'Open a document to check it.',
        'Approve it, or return it with a remark so the $trainee can re-upload.',
      ], numbered: true)
          .asTopic(Icons.fact_check_outlined),
    ];

extension on HelpEntry {
  _Topic asTopic(IconData icon) => _Topic(icon, this);
}
