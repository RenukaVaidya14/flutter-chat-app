import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../chat/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  final searchController =
  TextEditingController();

  String searchText = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Chat App"),
      ),

      body: Column(
        children: [

          /// Search Bar
          Padding(
            padding: const EdgeInsets.all(12),

            child: TextField(
              controller: searchController,

              onChanged: (value) {

                setState(() {
                  searchText = value
                      .toLowerCase();
                });
              },

              decoration: InputDecoration(
                hintText: "Search User",

                prefixIcon:
                const Icon(Icons.search),

                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          /// User List
          Expanded(
            child: StreamBuilder(

              stream: FirebaseFirestore.instance
                  .collection("users")
                  .snapshots(),

              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Text("No Users"),
                  );
                }

                final users =
                    snapshot.data!.docs;

                final filteredUsers = users
                    .where((user) {

                  final email = user['email']
                      .toString()
                      .toLowerCase();

                  return email.contains(
                      searchText);
                }).toList();

                return ListView.builder(

                  itemCount:
                  filteredUsers.length,

                  itemBuilder:
                      (context, index) {

                    final user =
                    filteredUsers[index];

                    return ListTile(

                      leading:
                      const CircleAvatar(
                        child: Icon(Icons.person),
                      ),

                      title:
                      Text(user['email']),

                      trailing: const Icon(
                        Icons.chat,
                      ),

                      onTap: () {

                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) =>
                                ChatScreen(

                                  receiverId:
                                  user['uid'],

                                  receiverEmail:
                                  user['email'],
                                ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}