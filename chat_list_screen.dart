import 'package:flutter/material.dart';
import 'chat_model.dart';
import 'chat_details_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // نسخة من البيانات الأصلية للتحكم بها (للحذف والبحث)
  List<Chat> filteredChats = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    // عند التشغيل لأول مرة، نعرض كل المحادثات
    filteredChats = chatsData;
  }

  // --- منطق البحث ---
  void _filterChats(String query) {
    setState(() {
      searchQuery = query;
      filteredChats = chatsData
          .where(
            (chat) => chat.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  // --- منطق الحذف ---
  void _deleteChat(int index) {
    setState(() {
      // نحذف من القائمة المعروضة ومن البيانات الأصلية أيضاً
      Chat chatToRemove = filteredChats[index];
      chatsData.remove(chatToRemove);
      filteredChats.removeAt(index);
    });

    // إشعار بسيط للمستخدم أسفل الشاشة
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Chat deleted"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Chats",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // تمرير دالة البحث للحقل
          _buildSearchBox(),
          Expanded(
            child: filteredChats.isEmpty
                ? const Center(
                    child: Text("No chats found"),
                  ) // حالة عدم وجود نتائج
                : ListView.separated(
                    itemCount: filteredChats.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, indent: 80),
                    itemBuilder: (context, index) {
                      final chat = filteredChats[index];

                      // استخدام Dismissible لإضافة خاصية "السحب للحذف"
                      return Dismissible(
                        key: Key(chat.name + chat.time), // مفتاح فريد لكل عنصر
                        direction: DismissDirection
                            .endToStart, // السحب من اليمين لليسار
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) => _deleteChat(index),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 30,
                            backgroundImage: NetworkImage(chat.imageUrl),
                          ),
                          title: Text(
                            chat.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            chat.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            chat.time,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ChatDetailsScreen(chat: chat),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        onChanged: (value) =>
            _filterChats(value), // استدعاء الفلترة عند كل حرف يكتبه المستخدم
        decoration: InputDecoration(
          hintText: "Search...",
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey[200],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
