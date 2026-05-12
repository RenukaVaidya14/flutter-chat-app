// import 'package:flutter/material.dart';
//
// class ChatScreen extends StatelessWidget {
//
//   final String receiverId;
//   final String receiverEmail;
//
//   const ChatScreen({
//     super.key,
//     required this.receiverId,
//     required this.receiverEmail,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//
//       appBar: AppBar(
//         title: Text(receiverEmail),
//       ),
//
//       body: Column(
//         children: [
//
//           /// Messages Area
//           Expanded(
//             child: ListView(
//               children: const [
//
//                 ListTile(
//                   title: Text("Hello"),
//                 ),
//
//                 ListTile(
//                   title: Text("How are you?"),
//                 ),
//               ],
//             ),
//           ),
//
//           /// Message Input
//           Padding(
//             padding: const EdgeInsets.all(10),
//
//             child: Row(
//               children: [
//
//                 Expanded(
//                   child: TextField(
//
//                     decoration: InputDecoration(
//                       hintText: "Enter message",
//
//                       border:
//                       OutlineInputBorder(
//                         borderRadius:
//                         BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(width: 10),
//
//                 CircleAvatar(
//                   child: IconButton(
//                     onPressed: () {},
//
//                     icon: const Icon(
//                       Icons.send,
//                     ),
//                   ),
//                 )
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {

  final String receiverId;
  final String receiverEmail;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverEmail,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends State<ChatScreen> {

  final messageController =
  TextEditingController();

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  /// Send Message
  Future<void> sendMessage() async {

    if (messageController.text
        .trim()
        .isEmpty) {
      return;
    }

    await _firestore
        .collection("messages")
        .add({

      "senderId":
      _auth.currentUser!.uid,

      "receiverId":
      widget.receiverId,

      "message":
      messageController.text.trim(),

      "timestamp":
      Timestamp.now(),
    });

    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {

    String currentUserId =
        _auth.currentUser!.uid;

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.receiverEmail),
      ),

      body: Column(
        children: [

          /// REALTIME MESSAGES
          Expanded(
            child: StreamBuilder(

              stream: _firestore
                  .collection("messages")
                  .orderBy("timestamp")
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {

                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final messages =
                    snapshot.data!.docs;

                return ListView(

                  children: messages.map((doc) {

                    final data =
                    doc.data();

                    /// Chat Filter
                    bool isChatBetweenUsers =

                        (data['senderId'] ==
                            currentUserId &&
                            data['receiverId'] ==
                                widget.receiverId)

                            ||

                            (data['senderId'] ==
                                widget.receiverId &&
                                data['receiverId'] ==
                                    currentUserId);

                    if (!isChatBetweenUsers) {
                      return Container();
                    }

                    bool isMe =
                        data['senderId'] ==
                            currentUserId;

                    return Align(

                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,

                      child: Container(

                        margin:
                        const EdgeInsets.all(10),

                        padding:
                        const EdgeInsets.all(12),

                        decoration: BoxDecoration(

                          color: isMe
                              ? Colors.blue
                              : Colors.grey.shade300,

                          borderRadius:
                          BorderRadius.circular(12),
                        ),

                        child: Text(

                          data['message'],

                          style: TextStyle(

                            color: isMe
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    );

                  }).toList(),
                );
              },
            ),
          ),

          /// MESSAGE INPUT
          Padding(
            padding: const EdgeInsets.all(10),

            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller:
                    messageController,

                    decoration: InputDecoration(

                      hintText:
                      "Enter message",

                      border:
                      OutlineInputBorder(

                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                CircleAvatar(
                  child: IconButton(

                    onPressed: sendMessage,

                    icon: const Icon(
                      Icons.send,
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}