import 'package:flutter/material.dart';
import '../models/motivational_quote.dart';
import '../theme/app_theme.dart';
import 'quote_card.dart';

class QuoteCarousel extends StatefulWidget {
  final double height;

  const QuoteCarousel({
    super.key,
    this.height = 200,
  });

  @override
  State<QuoteCarousel> createState() => _QuoteCarouselState();
}

class _QuoteCarouselState extends State<QuoteCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Quote carousel
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: MotivationalQuote.quotes.length,
            itemBuilder: (context, index) {
              return QuoteCard(
                quote: MotivationalQuote.quotes[index],
                height: widget.height,
              );
            },
          ),
        ),
        
        const SizedBox(height: AppTheme.spacing3),
        
        // Page indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            MotivationalQuote.quotes.length,
            (index) => AnimatedContainer(
              duration: AppTheme.durationNormal,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: _currentPage == index
                    ? AppTheme.primary
                    : AppTheme.textTertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
