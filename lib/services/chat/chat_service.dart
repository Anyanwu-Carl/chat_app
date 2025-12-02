import 'package:chat_app/models/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  // GET INSTANCE OF FIRESTORE & AUTH SERVICE
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // GET USER STREAM
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return _firestore.collection("Users").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // GO THROUGH EACH INDIVIDUAL USER
        final user = doc.data();

        // RETURN USER
        return user;
      }).toList();
    });
  }

  // SEND MESSAGE
  Future<void> sendMessage(String receiverID, message) async {
    // GET CURRENT USER INFO
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();

    // CREATE A NEW MESSAGE
    Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverID,
      message: message,
      timestamp: timestamp,
    );

    // CONSTRUCT CHAT ROOM ID FOR BOTH USERS SORTED TO ENSURE UNIQUENESS
    List<String> ids = [currentUserID, receiverID];
    ids.sort(); //SORTS IDS TO ENSURE CONSISTENCY (THIS ENSURES THE CHATROOM ID IS THE SAME FOR BOTH USETS)
    String chatRoomID = ids.join("_");

    // ADD NEW MESSAGE TO DATABASE
    await _firestore
        .collection("chat_rooms")
        .doc(chatRoomID)
        .collection("messages")
        .add(newMessage.toMap());
  }

  // GET MESSAGES
  Stream<QuerySnapshot> getMessages(String userID, otherUserID) {
    // CONSTRUCT CHAT ROOM ID FOR BOTH USERS SORTED TO ENSURE UNIQUENESS
    List<String> ids = [userID, otherUserID];
    ids.sort();
    String chatRoomID = ids.join("_");

    return _firestore
        .collection("chat_rooms")
        .doc(chatRoomID)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
