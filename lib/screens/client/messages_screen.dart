import 'package:flutter/material.dart';
import '../../services/message_service.dart';
import '../../models/message_model.dart';

class MessagesScreen1 extends StatefulWidget {
  final int convId;
  final int currentUserId;
  final int interlocutorId;
  final String? interlocutorName;

  const MessagesScreen1({
    Key? key,
    required this.convId,
    required this.currentUserId,
    required this.interlocutorId,
    this.interlocutorName,
  }) : super(key: key);

  @override
  State<MessagesScreen1> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen1> {
  List<Message> _messages = [];
  final TextEditingController _textController = TextEditingController();
  late Future<List<Message>> _initialLoadFuture;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initialLoadFuture = _fetchMessages();
  }

  Future<List<Message>> _fetchMessages() async {
    final data = await MessageService.getMessages(
      widget.convId,
      widget.currentUserId,
    );

    data.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    setState(() {
      _messages = data;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    return data;
  }

  void _handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();

    final temp = Message(
      id: 0,
      conversationId: widget.convId,
      senderId: widget.currentUserId,
      senderName: 'Moi',
      contenu: text,
      isRead: false, // pas encore lu
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.insert(0, temp);
    });

    _scrollToBottom();

    final sent = await MessageService.sendMessage(
      convId: widget.convId,
      senderId: widget.currentUserId,
      contenu: text,
    );

    if (sent != null) {
      setState(() {
        final index = _messages.indexOf(temp);
        if (index != -1) _messages[index] = sent;
      });
    } else {
      setState(() => _messages.remove(temp));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Échec de l'envoi")),
      );
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final m = _messages[index];
                final isMe = m.senderId == widget.currentUserId;
                return MessageBubble(message: m, isMe: isMe);
              },
            ),
          ),
          _buildComposer(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xff075E54),
      title: Text(widget.interlocutorName ?? "Discussion"),
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _textController,
                  decoration: const InputDecoration(
                    hintText: "Message",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              backgroundColor: const Color(0xff075E54),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _handleSend,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.contenu,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),

            /// 🔥 HEURE + ✓✓ WHATSAPP
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.done_all, // ✓✓
                    size: 16,
                    color: message.isRead
                        ? Colors.blue // lu
                        : Colors.grey, // envoyé / livré
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
