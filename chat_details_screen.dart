import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data'; 
import 'chat_model.dart';

class ChatDetailsScreen extends StatefulWidget {
  final Chat chat;
  const ChatDetailsScreen({super.key, required this.chat});

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    setState(() {
      _messages.add({
        "type": "text",
        "text": _messageController.text,
        "isMe": true,
      });
    });
    _messageController.clear();
    _scrollToBottom();
  }

  
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {

      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        _messages.add({
          "type": "image",
          "bytes": bytes, 
                    "isMe": true,
        });
      });
      _scrollToBottom();
    }
  }

  // دالة اختيار الملف المحدثة للويب
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        _messages.add({
          "type": "file",
          "fileName": result.files.first.name,
          "isMe": true,
        });
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(widget.chat.imageUrl)),
            const SizedBox(width: 10),
            Text(widget.chat.name),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.photo), onPressed: _pickImage),
          IconButton(
            icon: const Icon(Icons.file_present),
            onPressed: _pickFile,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _buildMessageBubble(_messages[index]),
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    bool isMe = message['isMe'];
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: isMe ? Colors.blueAccent : Colors.grey[300],
          borderRadius: BorderRadius.circular(15),
        ),
        child: _buildMessageContent(message),
      ),
    );
  }

  Widget _buildMessageContent(Map<String, dynamic> message) {
    if (message['type'] == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.memory(
          message['bytes'], 
          width: 250,
          fit: BoxFit.cover,
        ),
      );
    } else if (message['type'] == 'file') {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              message['fileName'],
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        message['text'] ?? "",
        style: TextStyle(color: isMeColor(message['isMe'])),
      ),
    );
  }

  Color isMeColor(bool isMe) => isMe ? Colors.white : Colors.black87;

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Type a message...",
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blueAccent),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
