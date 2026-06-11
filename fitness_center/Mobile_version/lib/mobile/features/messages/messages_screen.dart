// ═══════════════════════════════════════════════════════════════
// Messages Screen — Chat between trainer and trainee
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';

class MessagesScreen extends ConsumerStatefulWidget {
  final String otherUserId;
  final String otherUserName;
  const MessagesScreen({super.key, required this.otherUserId, required this.otherUserName});
  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() { _msgCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox();

    final svc = ref.watch(mobileServiceProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.otherUserName, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16)),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _messageStream(user.id, widget.otherUserId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: MobileColors.primary));
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return Center(child: Text(l10n.noMessages, style: GoogleFonts.inter(color: MobileColors.darkText3)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = messages[i];
                    final isMe = msg['sender_id'] == user.id;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMe ? MobileColors.primary : MobileColors.darkSurface2,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          msg['content'] ?? '',
                          style: GoogleFonts.inter(
                            color: isMe ? const Color(0xFF051424) : MobileColors.darkText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              border: Border(top: BorderSide(color: MobileColors.darkBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    maxLength: 1000,
                    buildCounter: (context, {required currentLength, required isFocused, required maxLength}) => null,
                    style: GoogleFonts.inter(color: MobileColors.darkText),
                    decoration: InputDecoration(
                      hintText: l10n.typeMessage,
                      hintStyle: GoogleFonts.inter(color: MobileColors.darkText3),
                      filled: true,
                      fillColor: MobileColors.darkSurface3,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: MobileColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.send_rounded, color: Color(0xFF051424), size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Stream<List<Map<String, dynamic>>> _messageStream(String userId, String otherId) async* {
    final svc = ref.read(mobileServiceProvider);
    while (true) {
      try {
        final msgs = await svc.getMessages(userId, otherId);
        yield msgs.map((m) => {
          'sender_id': m.senderId,
          'receiver_id': m.receiverId,
          'content': m.content,
          'created_at': m.createdAt?.toIso8601String(),
        }).toList();
      } catch (_) {
        yield [];
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<void> _sendMessage() async {
    final user = ref.read(mobileAuthProvider);
    if (user == null || _msgCtrl.text.trim().isEmpty) return;
    final svc = ref.read(mobileServiceProvider);
    await svc.sendMessage(senderId: user.id, receiverId: widget.otherUserId, content: _msgCtrl.text.trim());
    _msgCtrl.clear();
  }
}
