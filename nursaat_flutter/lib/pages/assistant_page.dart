import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../providers/chat_provider.dart';
import '../providers/app_provider.dart';
import '../models/chat_message.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final app = context.watch<AppProvider>();
    final active = chat.activeChat;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Messages or empty state
            Expanded(
              child: active == null
                  ? const Center(child: CircularProgressIndicator())
                  : active.messages.isEmpty
                      ? _buildEmptyState()
                      : _buildChatView(chat, app),
            ),
            // Input area
            _buildInput(chat, app),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 56, color: AppColors.accent.withValues(alpha: 0.6)),
            const SizedBox(height: 24),
            Text('AI Көмекші', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(
              'Көңіл-күйіңізді сипаттаңыз,\nмен сізге дұғаны ұсынамын.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatView(ChatProvider chat, AppProvider app) {
    final active = chat.activeChat!;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: active.messages.length + (chat.isLoading ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (i == active.messages.length) {
          return Align(
            alignment: Alignment.centerLeft,
            child: NeumorphismCard(
              padding: const EdgeInsets.all(14),
              child: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          );
        }
        return _buildBubble(active.messages[i]);
      },
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    if (msg.role == ChatRole.error) {
      return Align(alignment: Alignment.centerLeft, child: NeumorphismCard(
        padding: const EdgeInsets.all(12),
        child: Text(msg.content as String, style: GoogleFonts.inter(color: Colors.red, fontSize: 14)),
      ));
    }
    if (msg.role == ChatRole.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(18).copyWith(bottomRight: const Radius.circular(4)),
          ),
          child: Text(msg.content as String, style: GoogleFonts.inter(color: Colors.white, fontSize: 15, height: 1.4)),
        ),
      );
    }
    final c = msg.content;
    if (c is Map<String, dynamic>) {
      return Align(
        alignment: Alignment.centerLeft,
        child: NeumorphismCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (c['title'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(c['title'] as String, style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.accent, fontSize: 16)),
              ),
            if (c['arabic'] != null && (c['arabic'] as String).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(c['arabic'] as String, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: GoogleFonts.amiri(fontSize: 24, height: 1.8)),
              ),
            if (c['transliteration_kz'] != null && (c['transliteration_kz'] as String).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(c['transliteration_kz'] as String, style: GoogleFonts.inter(fontStyle: FontStyle.italic, fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
              ),
            if (c['translation_kz'] != null && (c['translation_kz'] as String).isNotEmpty)
              Text(c['translation_kz'] as String, style: GoogleFonts.inter(fontSize: 15, height: 1.6)),
            if (c['explanation'] != null && (c['explanation'] as String).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: NeumorphismCard(
                  padding: const EdgeInsets.all(14),
                  child: Text(c['explanation'] as String, style: GoogleFonts.inter(fontSize: 13, height: 1.6)),
                ),
              ),
          ]),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildInput(ChatProvider chat, AppProvider app) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          // New chat button
          GestureDetector(
            onTap: () => chat.startNewChat(),
            child: Container(
              width: 44,
              height: 44,
              decoration: neumorphismInset(context, radius: 22),
              child: const Icon(Icons.add_rounded, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          // Text field
          Expanded(
            child: Container(
              decoration: neumorphismInset(context, radius: 24),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: chat.isLoading ? 'Жауап дайындалып жатыр...' : 'Хабарлама жазыңыз...',
                  hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                style: GoogleFonts.inter(fontSize: 15),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty && !chat.isLoading) {
                    chat.sendMessage(v, app.userProfile);
                    _controller.clear();
                    _scrollToBottom();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Send button
          GestureDetector(
            onTap: chat.isLoading ? null : () {
              final t = _controller.text;
              if (t.trim().isNotEmpty) {
                chat.sendMessage(t, app.userProfile);
                _controller.clear();
                _scrollToBottom();
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: chat.isLoading ? Colors.grey.shade300 : AppColors.accent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: chat.isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
