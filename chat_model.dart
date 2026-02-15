class Chat {
  final String name;
  final String lastMessage;
  final String time;
  final String imageUrl;

  Chat({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.imageUrl,
  });
}

// Dummy data for testing
final List<Chat> chatsData = [
  Chat(
    name: "Ahmed Mohamed",
    lastMessage: "Shall we meet today?",
    time: "10:30 AM",
    imageUrl: "https://i.pravatar.cc/150?u=1",
  ),
  Chat(
    name: "Sara Ali",
    lastMessage: "Thanks for your help!",
    time: "9:15 AM",
    imageUrl: "https://i.pravatar.cc/150?u=2",
  ),
  Chat(
    name: "Khaled Abdullah",
    lastMessage: "I sent the files.",
    time: "Yesterday",
    imageUrl: "https://i.pravatar.cc/150?u=2",
  ),
];
