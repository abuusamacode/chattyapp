class ChatDateHelper {
  /// Groups messages by date label: Today, Yesterday, or formatted date.
  static Map<String, List<T>> groupMessagesByDate<T>(
      List<T> messages, DateTime Function(T) dateExtractor) {
    final Map<String, List<T>> grouped = {};

    for (var msg in messages) {
      final dateKey = getDateLabel(dateExtractor(msg));
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(msg);
    }

    return grouped;
  }

  static List<dynamic> groupMessagesByDateWithList<T>(
    List<T> messages, {
    DateTime Function(T)? dateExtractor,
  }) {
    if (messages.isEmpty) {
      return [];
    }

    final List<dynamic> items = [];
    String? lastDateLabel;

    for (final message in messages) {
      final messageDate = dateExtractor != null
          ? dateExtractor(message)
          : (message as dynamic).timestamp;
      final dateLabel = getDateLabel(messageDate);

      if (dateLabel != lastDateLabel) {
        items.add(dateLabel);
        lastDateLabel = dateLabel;
      }
      items.add(message);
    }

    return items;
  }

  /// Returns label based on message date.
  static String getDateLabel(DateTime dateTime) {
    final now = DateTime.now();
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (messageDate == today) return "Today";
    if (messageDate == yesterday) return "Yesterday";

    return "${dateTime.day} ${_monthName(dateTime.month)} ${dateTime.year}";
  }

  static String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month - 1];
  }
}