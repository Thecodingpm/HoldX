class MotivationalQuote {
  final String text;
  final String author;
  final String imagePath;

  const MotivationalQuote({
    required this.text,
    required this.author,
    required this.imagePath,
  });

  /// Curated list of motivational quotes
  static const List<MotivationalQuote> quotes = [
    MotivationalQuote(
      text: "You don't lose when you fall. You lose when you stop trying.",
      author: "Anonymous",
      imagePath: "assets/images/quotes/quote_bg_1.png",
    ),
    MotivationalQuote(
      text: "Discipline is freedom.",
      author: "Jocko Willink",
      imagePath: "assets/images/quotes/quote_bg_2.png",
    ),
    MotivationalQuote(
      text: "One day or day one — you decide.",
      author: "Anonymous",
      imagePath: "assets/images/quotes/quote_bg_3.png",
    ),
    MotivationalQuote(
      text: "Small progress is still progress.",
      author: "Anonymous",
      imagePath: "assets/images/quotes/quote_bg_4.png",
    ),
    MotivationalQuote(
      text: "The best time to plant a tree was 20 years ago. The second best time is now.",
      author: "Chinese Proverb",
      imagePath: "assets/images/quotes/quote_bg_5.png",
    ),
    MotivationalQuote(
      text: "Your future self is watching you right now through memories.",
      author: "Anonymous",
      imagePath: "assets/images/quotes/quote_bg_6.png",
    ),
    MotivationalQuote(
      text: "Every saint has a past, and every sinner has a future.",
      author: "Oscar Wilde",
      imagePath: "assets/images/quotes/quote_bg_7.png",
    ),
  ];

  /// Get a random quote
  static MotivationalQuote getRandom() {
    final now = DateTime.now();
    final index = now.day % quotes.length;
    return quotes[index];
  }

  /// Get quote for today (changes daily)
  static MotivationalQuote getDaily() {
    return getRandom();
  }
}
