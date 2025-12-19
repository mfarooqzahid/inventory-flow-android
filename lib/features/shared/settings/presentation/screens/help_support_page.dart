import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'icon': CupertinoIcons.mail_solid,
        'title': 'Change Email',
        'type': 'email-change',
      },
      {
        'icon': CupertinoIcons.ant_fill,
        'title': 'Report a Bug',
        'type': 'bug-report',
      },
      {
        'icon': CupertinoIcons.chat_bubble_2_fill,
        'title': 'Send Feedback',
        'type': 'feedback',
      },
      {
        'icon': CupertinoIcons.lightbulb_fill,
        'title': 'Suggest a Feature',
        'type': 'feature-request',
      },
      {
        'icon': CupertinoIcons.lock_fill,
        'title': 'Login or Access Issue',
        'type': 'access-issue',
      },
      {
        'icon': CupertinoIcons.gear_solid,
        'title': 'Settings / Account Help',
        'type': 'account-help',
      },
      {
        'icon': CupertinoIcons.question_circle_fill,
        'title': 'Other',
        'type': 'other',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Help & Support'),
      ),
      body: SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: DefaultStyledContainer(
          child: NotificationListener(
            onNotification: (OverscrollIndicatorNotification notification) {
              notification.disallowIndicator();
              return true;
            },
            child: ListView(
              children: ListTile.divideTiles(
                context: context,
                tiles: List.generate(
                  items.length,
                  (index) {
                    final item = items[index];
                    return ListTile(
                      leading: Icon(item['icon'] as IconData),
                      title: Text(item['title'] as String),
                      trailing: const Icon(CupertinoIcons.chevron_forward,
                          color: CupertinoColors.systemGrey),
                      onTap: () {
                        context.pushNamed(
                          'send-message',
                          pathParameters: {
                            "title": item['title'] as String,
                            "type": item['type'] as String,
                          },
                        );
                      },
                    );
                  },
                ),
              ).toList(),
            ),
          ),
        ),
      )),
    );
  }
}
