import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/services.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/developers_card.dart';
import 'help_support_screen.dart';

/// Where support messages are sent: every developer that has an email in
/// the About screen's team list ([kDevelopers]).
List<String> get kSupportEmails => [
      for (final d in kDevelopers)
        if (d.email != null) d.email!,
    ];

/// Lets the user write a support message, then hands it to their email app
/// (pre-addressed, with their account details attached for context).
class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen({super.key});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  static const _categories = [
    'Account / Login',
    'Attendance',
    'Activities / Modules',
    'Documents / Certificates',
    'Bug report',
    'Suggestion',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  String _category = _categories.first;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  String _composeBody() {
    final s = Session.instance;
    final details = <String>[
      if (s.name.isNotEmpty) 'Name: ${s.name}',
      if (s.email.isNotEmpty) 'Email: ${s.email}',
      if (s.idNumber.isNotEmpty) 'ID: ${s.idNumber}',
      'Role: ${s.role.isEmpty ? 'unknown' : s.role}',
      'Program: ${s.program}',
      'Platform: ${kIsWeb ? 'web' : defaultTargetPlatform.name}',
      'Sent: ${DateTime.now().toString().substring(0, 16)}',
    ];
    return '${_message.text.trim()}\n\n'
        '-----\n'
        'Category: $_category\n'
        '${details.join('\n')}';
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final subject = '[NSTP Portal Support] $_category: ${_subject.text.trim()}';
    final body = _composeBody();
    // Built by hand so spaces become %20 (Uri.queryParameters would use '+',
    // which several mail apps show literally).
    final uri = Uri.parse(
      'mailto:${kSupportEmails.join(',')}'
      '?subject=${Uri.encodeComponent(subject)}'
      '&body=${Uri.encodeComponent(body)}',
    );

    bool opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;

    if (opened) {
      AppSnack.success(context, 'Your email app is open. Tap Send there to finish.');
    } else {
      await Clipboard.setData(ClipboardData(
        text: 'To: ${kSupportEmails.join(', ')}\nSubject: $subject\n\n$body',
      ));
      if (!mounted) return;
      AppSnack.error(
        context,
        'No email app found. Your message was copied — paste it into an email to ${kSupportEmails.first}.',
      );
    }
  }

  InputDecoration _decoration(String label, {String? hint}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppColors.radiusSm),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      filled: true,
      fillColor: AppColors.grey50,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primaryMaroon, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: helpAppBar(context, 'Contact Support'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Send us a message',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryMaroon,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Describe your concern and we\'ll get back to you through your email. '
                'Your account details and the time are attached automatically. '
                'Never include your password or any verification code.',
                style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: _decoration('Category'),
                items: [
                  for (final c in _categories) DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _subject,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration('Subject', hint: 'e.g. Cannot scan the QR code'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a subject.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _message,
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(
                  'Message',
                  hint: 'What were you doing, and what exact error message did you see?',
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Please describe your concern (at least 10 characters).'
                    : null,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text(
                    'Send Message',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMaroon,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Or reach the team directly',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              const DevelopersCard(),
            ],
          ),
        ),
      ),
    );
  }
}
