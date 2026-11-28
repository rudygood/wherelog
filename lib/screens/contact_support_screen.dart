import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import 'about_screen.dart';

/// Contact / Support — the menu tile's page ("Feedback, report issue").
/// Primarily an email page: one address, one button, and the version
/// prefilled so a report arrives with the one fact support always
/// needs first.
///
/// The address is support@wherelog.app (Rudy, 2026-11-12) — a
/// placeholder until he acquires the wherelog.app domain and sets up
/// mail for it; the address will not receive mail until then. Nothing
/// on this page says that to the user: the page is written as if the
/// address is live, because it will be by the time the app ships.
///
/// No mail account, no problem: the address is shown as copyable text
/// beside the button, and if the mail app cannot be opened the user is
/// told to copy the address instead of watching a silent failure.
/// Nothing is sent from the app except what the user writes, plus the
/// app version in the email's subject and opening line.
class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  static const String supportEmail = 'support@wherelog.app';

  Future<void> _emailSupport(BuildContext context) async {
    // Build the query by hand with encodeComponent: queryParameters encodes
    // spaces as '+', which Outlook shows literally in the composed email.
    // encodeComponent uses %20, which every mail app decodes back to a space.
    final subject = 'WhereLog Support — ${AboutScreen.versionLabel}';
    final body = '${AboutScreen.versionLabel}\n\n';
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(body)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No mail app is set up on this device. Copy the address above and send your message from another mail app.',
        ),
      ),
    );
  }

  Future<void> _copyAddress(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email address copied')),
    );
  }

  Widget _envelopeCard(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Center(
      child: SizedBox(
        width: screenWidth >= 600 ? (screenWidth - 32) / 3 : null,
        child: AspectRatio(
      aspectRatio: 0.904,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/icon/contact_envelope.png',
                  fit: BoxFit.contain,
                  color: AppColors.textPrimary,
                ),
              ),
              Positioned(
                top: h * 0.27,
                left: 24,
                right: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('EMAIL', style: AppText.dialogTitle),
                    IconButton(
                      icon: Icon(Icons.copy, size: 22, color: AppColors.textPrimary),
                      tooltip: 'Copy email address',
                      onPressed: () => _copyAddress(context),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: h * 0.405,
                left: 20,
                right: 20,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SelectableText(
                    supportEmail,
                    textAlign: TextAlign.center,
                    style: AppText.dialogItem,
                  ),
                ),
              ),
              Positioned(
                left: constraints.maxWidth > 300 ? 36 : 12,
                right: constraints.maxWidth > 300 ? 36 : 12,
                bottom: h * 0.16,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: AppButton.primary,
                    onPressed: () => _emailSupport(context),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Compose/Send Email',
                          textAlign: TextAlign.center,
                          style: AppText.buttonPrimary),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const AppHeader(screenName: 'Contact / Support'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Text(
                'If you have questions, feedback, or a problem to report —\nwe would like to hear it.',
                textAlign: TextAlign.center,
                style: AppText.dialog.copyWith(fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            _envelopeCard(context),
            const SizedBox(height: 20),
            Align(
              alignment: MediaQuery.of(context).size.width >= 600
                  ? Alignment.center
                  : Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: MediaQuery.of(context).size.width >= 600
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text('THINGS TO INCLUDE:', style: AppText.dialogSection.copyWith(fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('• What you were doing.', style: AppText.dialog.copyWith(fontSize: 13)),
                  Text('• What happened.', style: AppText.dialog.copyWith(fontSize: 13)),
                  Text('• What you expected.', style: AppText.dialog.copyWith(fontSize: 13)),
                  Text('• App version (automatic)', style: AppText.dialog.copyWith(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('PRIVACY', style: AppText.dialogSection.copyWith(fontSize: 13)),
            const SizedBox(height: 4),
            Text(
              'Your email contains only what you write, plus the app version shown below. Nothing else is sent from the app.',
              style: AppText.dialog,
            ),
            const SizedBox(height: 20),
            Text('VERSION', style: AppText.dialogSection.copyWith(fontSize: 13)),
            const SizedBox(height: 4),
            Text(AboutScreen.versionLabel, style: AppText.dialogItem),
          ],
        ),
      ),
    );
  }
}
