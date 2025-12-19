import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/logger/logger.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MessageScreen extends StatefulWidget {
  final String title;
  final String type;
  const MessageScreen({
    super.key,
    required this.title,
    required this.type,
  });

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _subjectController.text = widget.title;
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    final type = widget.type;

    try {
      await supabase.from('inbox').insert({
        'user_id': user?.id,
        'subject': subject,
        'message': message,
        'type': type,
      });

      _messageController.clear();

      if (!mounted) return;
      showSuccessToast(message: 'Message sent');
      context.pop();
    } catch (e) {
      String message = "Unkown error occured, sending you message";
      Logger.log("sendMessage() : ${e.toString()}");
      if (e is PostgrestException) {
        message = e.message;
      }
      if (e is SocketException) {
        message = e.message;
      }
      showErrorToast(message: message);
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Message'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: NotificationListener(
            onNotification: (OverscrollIndicatorNotification notification) {
              notification.disallowIndicator();
              return true;
            },
            child: SingleChildScrollView(
              child: Column(
                spacing: 6,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Subject",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                  ),
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(
                      hintText: 'Subject',
                    ),
                    maxLength: 70,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Enter a subject'
                        : null,
                  ),
                  Text(
                    "Message",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                  ),
                  TextFormField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message here...',
                    ),
                    maxLines: 7,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Enter a message'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  _isSending
                      ? const Center(child: LoadingIndicator())
                      : FilledButton(
                          onPressed: _sendMessage,
                          child: const Text('Send'),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
