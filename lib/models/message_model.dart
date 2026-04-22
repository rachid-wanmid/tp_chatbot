enum MessageType { user, bot }

class Message {
  final String text;
  final MessageType type;
  final String? action; // To trigger special UI like "locate_pharmacies"
  final DateTime timestamp;

  Message({
    required this.text,
    required this.type,
    this.action,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
