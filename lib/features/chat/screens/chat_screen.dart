import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:education_group_chat/features/auth/providers/auth_provider.dart';
import 'package:education_group_chat/features/chat/providers/chat_provider.dart';
import 'package:education_group_chat/core/constants/constants.dart';
import 'package:education_group_chat/features/settings/screens/settings_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _editingMessageId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).setChatActive(true);
    });
  }

  @override
  void dispose() {
    Provider.of<ChatProvider>(context, listen: false).setChatActive(false);
    super.dispose();
  }

  String _formatTimeAgo(int timestamp) {
    final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(timestamp));
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light grey background
      appBar: AppBar(
        title: const Text('SSC Batch Group', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All SMS',
            onPressed: () async {
              await chatProvider.clearAllMessages();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatProvider.messages.isEmpty
                ? const Center(
                    child: Text(
                      'No messages yet. Say hi!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      // Reverse index to get the latest messages at the bottom
                      final message = chatProvider.messages[chatProvider.messages.length - 1 - index];
                      final isMe = message.senderId == user?.uid;

                      // Mark as seen if it's someone else's message and we are viewing it
                      if (!isMe && !message.isSeen) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          chatProvider.markMessageAsSeen(message.id);
                        });
                      }

                      // Presence logic
                      final senderPresence = chatProvider.userPresence[message.senderId];
                      final isOnline = senderPresence?['status'] == 'online';
                      final lastActive = senderPresence?['lastActive'] as int?;

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          child: Column(
                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onLongPress: () {
                                  showModalBottomSheet(
                                    context: context,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                    ),
                                    builder: (context) => SafeArea(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(height: 8),
                                          Container(
                                            width: 40,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          ListTile(
                                            leading: const Icon(Icons.copy, color: Colors.black87),
                                            title: const Text('Copy'),
                                            onTap: () {
                                              Clipboard.setData(ClipboardData(text: message.text));
                                              Navigator.pop(context);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Message copied')),
                                              );
                                            },
                                          ),
                                          if (isMe)
                                            ListTile(
                                              leading: const Icon(Icons.edit, color: Colors.blue),
                                              title: const Text('Edit', style: TextStyle(color: Colors.blue)),
                                              onTap: () {
                                                Navigator.pop(context);
                                                setState(() {
                                                  _editingMessageId = message.id;
                                                  _messageController.text = message.text;
                                                });
                                              },
                                            ),
                                          ListTile(
                                            leading: const Icon(Icons.delete_outline, color: Colors.orange),
                                            title: const Text('Delete for me', style: TextStyle(color: Colors.orange)),
                                            onTap: () {
                                              chatProvider.deleteMessageForMe(message.id);
                                              Navigator.pop(context);
                                            },
                                          ),
                                          if (isMe)
                                            ListTile(
                                              leading: const Icon(Icons.delete_forever, color: Colors.red),
                                              title: const Text('Delete for everyone', style: TextStyle(color: Colors.red)),
                                              onTap: () {
                                                chatProvider.deleteMessage(message.id);
                                                Navigator.pop(context);
                                              },
                                            ),
                                          const SizedBox(height: 16),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: isMe ? AppColors.primaryColor : Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(16),
                                      topRight: const Radius.circular(16),
                                      bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(0),
                                      bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(16),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ],
                                  ),
                                  child: Text(
                                    message.text,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black87,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isMe && message.isSeen)
                                    const Text('seen', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                  if (isMe && message.isSeen)
                                    const SizedBox(width: 6),
                                    
                                  if (!isMe) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isOnline ? Colors.green : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    if (!isOnline && lastActive != null)
                                      Text(
                                        _formatTimeAgo(lastActive),
                                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                                      ),
                                  ],
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          // Chat Input Area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_editingMessageId != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 16, color: Colors.blue),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Editing message...',
                              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _editingMessageId = null;
                                _messageController.clear();
                              });
                            },
                            child: const Icon(Icons.close, size: 20, color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: _editingMessageId != null ? 'Edit message...' : 'Type a message...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          ),
                        ),
                      ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(_editingMessageId != null ? Icons.check : Icons.send, color: Colors.white),
                      onPressed: () async {
                        if (user != null && _messageController.text.trim().isNotEmpty) {
                          if (_editingMessageId != null) {
                            await chatProvider.updateMessage(_editingMessageId!, _messageController.text.trim());
                            setState(() {
                              _editingMessageId = null;
                            });
                          } else {
                            await chatProvider.sendMessage(
                              user.uid,
                              _messageController.text.trim(),
                            );
                          }
                          _messageController.clear();
                        }
                      },
                    ),
                  )
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
