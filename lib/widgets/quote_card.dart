import 'package:flutter/material.dart';
import 'dart:io';
import '../models/motivational_quote.dart';
import '../theme/app_theme.dart';

class QuoteCard extends StatelessWidget {
  final MotivationalQuote quote;
  final double? height;

  const QuoteCard({
    super.key,
    required this.quote,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? 200,
      margin: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing4,
        vertical: AppTheme.spacing2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            _buildBackgroundImage(),
            
            // Dark gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.4),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            
            // Quote content
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quote text
                  Text(
                    '"${quote.text}"',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacing3),
                  
                  // Author
                  Text(
                    '— ${quote.author}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundImage() {
    // Check if image exists, otherwise show gradient fallback
    final file = File(quote.imagePath);
    
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
      );
    } else {
      // Fallback gradient if image doesn't exist
      return Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.gradientGlow,
        ),
      );
    }
  }
}
