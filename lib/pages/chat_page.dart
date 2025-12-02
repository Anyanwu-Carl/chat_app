import 'package:chat_app/components/chat_bubble.dart';
import 'package:chat_app/components/my_text_field.dart';
import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/services/chat/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

  ChatPage({super.key, required this.receiverEmail, required this.receiverID});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // TEXT CONTROLLER
  final TextEditingController _messageController = TextEditingController();

  // CHAT AND AUTH SERVICE
  final ChatService _chatService = ChatService();

  final AuthService _authService = AuthService();

  // FOR TEXTFIELD FOCUS
  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // ADD LISTENER TO FOCUS NODE
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        // CAUSE A DELAY SO THE KEYBOARD HAS TIME TO SHOW UP
        // THEN THE AMOUNT OF REMAINING SPACE CAN BE CALCULATED
        // THEN SCROLL TO THE BOTTOM OF THE LISTVIEW
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });

    // WAIT FOR A BIT FOR LISTVIEW TO BE BUILT< THEN SCROLL TO BOTTOM
    Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // SCROLL CONTROLLER
  final ScrollController _scrollController = ScrollController();
  void scrollDown() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
    );
  }

  // SEND MESSAGE
  void sendMessage() async {
    // IF THERE'S SOMETHING INSIDE THE THE TEXTFIELD
    if (_messageController.text.isNotEmpty) {
      // SEND MESSAGE
      await _chatService.sendMessage(
        widget.receiverID,
        _messageController.text,
      );

      // CLEAR TEXT CONTROLLER
      _messageController.clear();
    }

    // SCROLL DOWN WHEN MESSAGE IS SENT
    scrollDown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(widget.receiverEmail),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
          // DISPLAY ALL MESSAGES
          Expanded(child: _buildMessageList()),

          // USER INPUT
          _buildUserInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    String senderID = _authService.getCurrentUser()!.uid;
    return StreamBuilder(
      stream: _chatService.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        // ERRORS
        if (snapshot.hasError) {
          return (Text("Error"));
        }

        // LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: const CircularProgressIndicator());
        }

        // RETURN LIST VIEW OF MESSAGES
        return ListView(
          controller: _scrollController,
          children: snapshot.data!.docs
              .map((doc) => _buildMessageItem(doc))
              .toList(),
        );
      },
    );
  }

  // BUILD MESSAGE ITEM
  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // IS CURRENT USER THE SENDER?
    bool isCurrentUser = data["senderID"] == _authService.getCurrentUser()!.uid;

    // ALIGN MESSAGES TO TH RIGHT IF CURRENT USER IS THE SENDER, OTHERWISE TO THE LEFT
    var alignment = isCurrentUser
        ? Alignment.centerRight
        : Alignment.centerLeft;

    return Container(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: isCurrentUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ChatBubble(message: data["message"], isCurrentUser: isCurrentUser),
        ],
      ),
    );
  }

  // BUILD MESSAGE INPUT
  Widget _buildUserInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 50.0),
      child: Row(
        children: [
          // TEXTFIELD SHOULD TAKE UP MOST OF THE SPACE
          Expanded(
            child: MyTextField(
              hintText: "Type a message",
              obscureText: false,
              focusNode: myFocusNode,
              controller: _messageController,
            ),
          ),

          // SEND BUTTON
          Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            margin: const EdgeInsets.only(right: 25.0),
            child: IconButton(
              onPressed: sendMessage,
              icon: Icon(Icons.arrow_upward, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
