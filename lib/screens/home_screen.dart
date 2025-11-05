import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final user = FirebaseAuth.instance.currentUser!;
  TextEditingController todoController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  String message = '';
  String search = '';

  Future<void> addTodo() async {
    try {
      await FirebaseFirestore.instance.collection('todo').add({
        'title': todoController.text,
        'time': FieldValue.serverTimestamp(),
        'check': false,
      });
      setState(() {
        message = 'Berhasil menambahkan data: ${todoController.text}';
      });
      todoController.clear();
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      setState(() {
        message = 'error $e';
      });
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> editTodo(id) async {
    try {
      FirebaseFirestore.instance.collection('todo').doc(id).update({
        'title': editingController.text,
      });
      setState(() {
        message = 'Berhasil ubah data menjadi: ${editingController.text}';
      });
      todoController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      setState(() {
        message = 'error: $e';
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TODO APP'),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text('Logout.'),
                    content: Text('Are you sure?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Tidak'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('berhasil Logout')),
                          );
                        },
                        child: Text('Ya'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Selamat Datang ${user.displayName ?? "User"}',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 20),

              TextField(
                decoration: InputDecoration(
                  hintText: 'Search to do anda',
                  labelText: 'search',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    search = value.toLowerCase();
                  });
                },
              ),
              SizedBox(height: 20),

              Expanded(
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('todo')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      Center(child: Text(snapshot.error.toString()));
                    }

                    final data = snapshot.data!.docs;
                    final searchData = data.where((element) {
                      final keyword = element['title'].toString().toLowerCase();
                      return keyword.contains(search);
                    }).toList();

                    if (searchData.isEmpty) {
                      return Center(child: Text("Tidak ada data '$search'"));
                    }
                    return ListView.builder(
                      itemCount: searchData.length,
                      itemBuilder: (context, index) {
                        final todo = searchData[index];
                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: todo['check'],
                              onChanged: (value) async {
                                await FirebaseFirestore.instance
                                    .collection('todo')
                                    .doc(todo.id)
                                    .update({'check': value});
                              },
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    editingController.text = todo['title'];
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text('Edit.'),
                                          content: Text(
                                            'Edit your current To Do!',
                                          ),

                                          actions: [
                                            TextField(
                                              controller: editingController,
                                              decoration: InputDecoration(
                                                labelText: 'Edit',
                                                hintText:
                                                    'Input your new title here.',
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 10),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  editTodo(todo.id);

                                                  Navigator.pop(context);
                                                },
                                                child: Text('Submit'),
                                              ),
                                            ),
                                            SizedBox(
                                              width: double.infinity,
                                              child: TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Text('Cancel'),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  icon: Icon(
                                    Icons.edit_note,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text('Delete To Do.'),
                                          content: Text('Are you sure?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text('Tidak'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                await FirebaseFirestore.instance
                                                    .collection('todo')
                                                    .doc(todo.id)
                                                    .delete();
                                                Navigator.pop(context);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Berhasil menghapus data: ${todo['title']}',
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text('Ya'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  icon: Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),

                            title: Text(
                              todo['title'],
                              style: TextStyle(
                                decoration: todo['check']
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsetsGeometry.all(10),
        child: TextField(
          controller: todoController,
          decoration: InputDecoration(
            suffixIcon: IconButton(
              onPressed: () {
                addTodo();
              },
              icon: Icon(Icons.send),
            ),
            labelText: 'Your To Do',
            hintText: 'Masukan To Do Baru Anda',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}
