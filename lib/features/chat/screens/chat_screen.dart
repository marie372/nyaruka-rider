import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

class _Message {
  final String text;
  final bool isDriver;
  final String time;
  final bool isRead;
  const _Message({
    required this.text,
    required this.isDriver,
    required this.time,
    this.isRead = true,
  });
}

class ChatScreen extends StatefulWidget {
  final String driverName;
  final String tripId;
  const ChatScreen({
    super.key,
    this.driverName = 'Jean-Pierre Habimana',
    this.tripId = 'NYA-2024-001',
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();

  final List<_Message> _messages = [
    _Message(text: 'Muraho! Ndaza vuba.', isDriver: true, time: '10:20'),
    _Message(text: 'Okay, I\'m waiting at the gate.', isDriver: false, time: '10:21'),
    _Message(text: 'Ndaza vuba!', isDriver: true, time: '10:22'),
    _Message(text: 'What car are you in?', isDriver: false, time: '10:23'),
    _Message(text: 'Toyota Corolla, white. RAB 4521E', isDriver: true, time: '10:23'),
    _Message(text: 'Perfect, I can see you!', isDriver: false, time: '10:24'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Message(
        text: text,
        isDriver: false,
        time:
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        isRead: false,
      ));
    });
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);

    // Simulate driver reply
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _messages.add(const _Message(
          text: 'Ego, ndaza!',
          isDriver: true,
          time: '10:26',
        ));
      });
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────
            _ChatHeader(
              driverName: widget.driverName,
              tripId: widget.tripId,
              onBack: () => context.pop(),
            ),

            // ── Messages ──────────────────────────────────
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.lg, vertical: AppSizes.md),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
                  final msg = _messages[i];
                  final showDate = i == 0 ||
                      _messages[i - 1].time.split(':')[0] !=
                          msg.time.split(':')[0];
                  return Column(
                    children: [
                      if (showDate) _DateChip(time: msg.time),
                      _MessageBubble(msg: msg),
                    ],
                  );
                },
              ),
            ),

            // ── Input bar ─────────────────────────────────
            _ChatInput(
              controller: _ctrl,
              focusNode: _focusNode,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Chat header ───────────────────────────────────────────
class _ChatHeader extends StatelessWidget {
  final String driverName;
  final String tripId;
  final VoidCallback onBack;

  const _ChatHeader({
    required this.driverName,
    required this.tripId,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSizes.sm, AppSizes.sm, AppSizes.lg, AppSizes.sm),
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary),
          ),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.bgCardLight,
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.primary.withOpacity(0.3), width: 2),
            ),
            child: const Center(
                child: Text('👨🏾', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driverName, style: AppTextStyles.h3),
                Row(
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(
                          color: AppColors.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 4),
                    Text('Online · Trip $tripId',
                        style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
          // Trip info button
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.info_outline_rounded,
                color: AppColors.textSecondary, size: AppSizes.iconMd),
          ),
        ],
      ),
    );
  }
}

// ── Date chip ─────────────────────────────────────────────
class _DateChip extends StatelessWidget {
  final String time;
  const _DateChip({required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSizes.sm),
            child: Text('Today · $time',
                style: AppTextStyles.caption.copyWith(fontSize: 10)),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }
}

// ── Message bubble ────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final _Message msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isDriver = msg.isDriver;
    return Align(
      alignment: isDriver ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: EdgeInsets.only(
          bottom: AppSizes.sm,
          left: isDriver ? 0 : 48,
          right: isDriver ? 48 : 0,
        ),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: AppSizes.sm),
        decoration: BoxDecoration(
          color: isDriver ? AppColors.bgCard : AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppSizes.radiusLg),
            topRight: const Radius.circular(AppSizes.radiusLg),
            bottomLeft: Radius.circular(
                isDriver ? AppSizes.xs : AppSizes.radiusLg),
            bottomRight: Radius.circular(
                isDriver ? AppSizes.radiusLg : AppSizes.xs),
          ),
          border: isDriver
              ? Border.all(color: AppColors.border)
              : null,
        ),
        child: Column(
          crossAxisAlignment: isDriver
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(
              msg.text,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDriver ? AppColors.textPrimary : AppColors.bgDark,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  msg.time,
                  style: AppTextStyles.caption.copyWith(
                    color: isDriver
                        ? AppColors.textMuted
                        : AppColors.bgDark.withOpacity(0.6),
                    fontSize: 10,
                  ),
                ),
                if (!isDriver) ...[
                  const SizedBox(width: 3),
                  Icon(
                    msg.isRead
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 12,
                    color: msg.isRead
                        ? AppColors.bgDark.withOpacity(0.8)
                        : AppColors.bgDark.withOpacity(0.5),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Chat input ────────────────────────────────────────────
class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  const _ChatInput({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.sm,
        AppSizes.sm,
        AppSizes.sm + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Emoji button
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.bgDark,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.emoji_emotions_outlined,
                  color: AppColors.textSecondary, size: AppSizes.iconMd),
            ),
          ),
          const SizedBox(width: AppSizes.sm),

          // Text field
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: AppTextStyles.bodyMedium,
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.bgDark,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusRound),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md, vertical: AppSizes.sm),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm),

          // Send button
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 40, height: 40,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded,
                  color: AppColors.bgDark, size: AppSizes.iconMd),
            ),
          ),
        ],
      ),
    );
  }
}