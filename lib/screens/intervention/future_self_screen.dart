import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptic_helper.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';
import '../../models/future_self_message.dart';
import '../../services/database_service.dart';

/// Screen for recording a personal message to future self
class FutureSelfScreen extends StatefulWidget {
  final FutureSelfMessage? existingMessage;

  const FutureSelfScreen({
    super.key,
    this.existingMessage,
  });

  @override
  State<FutureSelfScreen> createState() => _FutureSelfScreenState();
}

class _FutureSelfScreenState extends State<FutureSelfScreen> {
  final _textController = TextEditingController();
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingMessage?.textMessage != null) {
      _textController.text = widget.existingMessage!.textMessage!;
    }
    _textController.addListener(() {
      setState(() {
        _hasChanges = _textController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _saveMessage() async {
    if (_textController.text.trim().isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    HapticHelper.medium();

    final message = FutureSelfMessage(
      id: widget.existingMessage?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      textMessage: _textController.text.trim(),
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.saveFutureSelfMessage(message.toMap());

    if (mounted) {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message saved'),
          backgroundColor: AppTheme.success,
        ),
      );

      Navigator.of(context).pop(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            HapticHelper.light();
            Navigator.pop(context);
          },
        ),
        title: const Text('Message to Yourself'),
        backgroundColor: AppTheme.primaryBackground,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction
            Text(
              'Write a message to your future self',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'This message will be shown when you activate the intervention or try to access blocked content.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: AppTheme.spacing6),

            // Hint card
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing4),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.lightbulb,
                      size: 20,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Speak to yourself with compassion, like a supportive friend would.',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spacing6),

            // Text input
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: AppTheme.borderLight,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _textController,
                maxLines: 8,
                maxLength: 500,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Dear future me...',
                  hintStyle: TextStyle(
                    color: AppTheme.textTertiary,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(AppTheme.spacing4),
                  counterStyle: TextStyle(
                    color: AppTheme.textTertiary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spacing4),

            // Example prompts
            Text(
              'Need inspiration?',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPromptChip('Remember why you started'),
                _buildPromptChip('You are stronger than this'),
                _buildPromptChip('Think about tomorrow'),
                _buildPromptChip('You\'ve made it this far'),
              ],
            ),

            const SizedBox(height: AppTheme.spacing8),

            // Save button
            SizedBox(
              width: double.infinity,
              child: PremiumButton(
                text: _isSaving ? 'Saving...' : 'Save Message',
                icon: LucideIcons.save,
                isLoading: _isSaving,
                onPressed: _hasChanges ? _saveMessage : () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptChip(String text) {
    return GestureDetector(
      onTap: () {
        HapticHelper.light();
        _textController.text = text;
        _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: _textController.text.length),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.borderLight,
            width: 1,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
