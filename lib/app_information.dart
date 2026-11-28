import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum InformationPage {
  privacy('Privacy Policy'),
  terms('Terms and Conditions'),
  contact('Contact Us');

  const InformationPage(this.title);
  final String title;
}

class InformationLinks extends StatelessWidget {
  const InformationLinks({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 4,
    children: [
      for (final page in InformationPage.values)
        TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => _InformationScreen(page)),
          ),
          child: Text(page.title),
        ),
    ],
  );
}

class _InformationScreen extends StatefulWidget {
  const _InformationScreen(this.page);
  final InformationPage page;

  @override
  State<_InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<_InformationScreen> {
  late final publisher = _loadPublisher();

  Future<Map<String, String>> _loadPublisher() async {
    final text = await rootBundle.loadString('assets/publisher.json');
    return Map<String, String>.from(jsonDecode(text) as Map);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.page.title)),
    body: SafeArea(
      child: FutureBuilder<Map<String, String>>(
        future: publisher,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('App information could not load.'));
          }
          final details = snapshot.data;
          if (details == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final name = details['name']!.trim();
          final email = details['supportEmail']!.trim();
          final date = details['effectiveDate']!.trim();
          final retention = details['supportRetention']!.trim();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                children: [
                  if (name.isNotEmpty) Text('Published by $name'),
                  if (date.isNotEmpty && widget.page != InformationPage.contact)
                    Text('Effective $date'),
                  for (final (heading, paragraph) in _sections(
                    widget.page,
                  )) ...[
                    const SizedBox(height: 22),
                    Text(
                      heading,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    SelectableText(paragraph),
                  ],
                  if (widget.page == InformationPage.privacy &&
                      retention.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Retention and deletion',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    SelectableText(retention),
                  ],
                  const SizedBox(height: 22),
                  if (email.isEmpty)
                    const Text('Support contact details are pending.')
                  else ...[
                    SelectableText(email),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy support email'),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: email));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Support email copied.'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  List<(String, String)> _sections(InformationPage page) => switch (page) {
    InformationPage.privacy => const [
      (
        'Gameplay',
        'Arrow Burrow runs offline. The Android game has no accounts, advertising, or analytics. It does not transmit gameplay data to the publisher. Puzzle progress is held in memory during a play session.',
      ),
      (
        'Support messages',
        'If you email support, your email address and anything you include in your message are sent through your email provider to the publisher. That information can be used to respond to your request and investigate the issue you report.',
      ),
      (
        'Privacy requests',
        'Use the support address below to ask about your information or request deletion of a support message.',
      ),
    ],
    InformationPage.terms => const [
      (
        'Using the game',
        'Arrow Burrow is provided for personal gameplay. The game, artwork, and branding may be protected by intellectual property rights. Use of the game does not transfer ownership of those rights.',
      ),
      (
        'Updates and support',
        'Updates may change puzzles, features, or supported devices. Use the contact below to report problems or ask about the game.',
      ),
      (
        'Consumer rights',
        'These terms do not restrict rights or remedies you have under applicable consumer law.',
      ),
    ],
    InformationPage.contact => const [
      (
        'Game support',
        'Email us for gameplay help, accessibility feedback, bug reports, or privacy questions. For a bug report, include your device model, Android version, and the steps that triggered the issue.',
      ),
    ],
  };
}
