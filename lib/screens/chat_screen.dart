import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../models/message_model.dart';
import '../services/openai_service.dart';
import '../widgets/interactive_mascot.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final OpenAIService _openAIService = OpenAIService();
  bool _isTyping = false;
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _apiMessages = [];

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(Message(text: text, type: MessageType.user));
      _apiMessages.add({'role': 'user', 'content': text});
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();

    String response = await _openAIService.sendMessage(_apiMessages);
    String? action;

    if (response.contains('[ACTION: LOCATE_PHARMACIES]')) {
      action = 'locate_pharmacies';
      response = response.replaceAll('[ACTION: LOCATE_PHARMACIES]', '').trim();
    }

    setState(() {
      _messages.add(Message(text: response, type: MessageType.bot, action: action));
      _apiMessages.add({'role': 'assistant', 'content': response});
      _isTyping = false;
    });
    _scrollToBottom();
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.green.withOpacity(0.1),
              backgroundImage: const AssetImage('assets/mascot.png'),
              radius: 18,
            ),
            const SizedBox(width: 10),
            Text('Expert A2S', style: GoogleFonts.outfit(color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on, color: Color(0xFF2E7D32)),
            onPressed: () => Navigator.pushNamed(context, '/pharmacy'),
            tooltip: 'Trouver une pharmacie',
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.grey[600]),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _buildMessageBubble(message);
                    },
                  ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 10),
              child: Row(
                children: [
                  const SpinKitThreeBounce(color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 10),
                  Text('AI is thinking...', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const InteractiveMascot(size: 150),
          const SizedBox(height: 20),
          Text(
            'Comment puis-je vous aider, Lalla/Sidi ?',
            style: GoogleFonts.outfit(color: Colors.grey[400], fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isUser = message.type == MessageType.user;
    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF2E7D32) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isUser ? 20 : 0),
                bottomRight: Radius.circular(isUser ? 0 : 20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Text(
              message.text,
              style: GoogleFonts.outfit(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 15,
              ),
            ),
          ),
        ),
        if (message.action == 'locate_pharmacies') _buildPharmacyList(),
      ],
    );
  }

  Widget _buildPharmacyList() {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildMiniPharmacyCard('Pharmacie du Port', 'Casablanca'),
          _buildMiniPharmacyCard('Pharmacie Royale', 'Rabat'),
          _buildMiniPharmacyCard('Pharmacie Majorelle', 'Marrakech'),
        ],
      ),
    );
  }

  Widget _buildMiniPharmacyCard(String name, String city) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_pharmacy, color: Color(0xFF2E7D32), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.outfit(color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(city, style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 5),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/pharmacy'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
              minimumSize: const Size(double.infinity, 30),
              elevation: 0,
            ),
            child: Text('Voir sur la carte', style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: Colors.black38),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: const Color(0xFF2E7D32),
            radius: 25,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
