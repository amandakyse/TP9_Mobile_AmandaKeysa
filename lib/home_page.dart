
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _tugasController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Menambahkan tugas baru
  void _tambahTugas() {
    final user = _auth.currentUser;

    if (user != null && _tugasController.text.trim().isNotEmpty) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .add({
        'task': _tugasController.text.trim(),
        'isCompleted': false,
        'createdAt': Timestamp.now(),
      });

      _tugasController.clear();
    }
  }

  // Mengubah status tugas
  void _ubahStatus(
    DocumentReference reference,
    bool status,
  ) {
    reference.update({
      'isCompleted': status,
    });
  }

  // Menghapus tugas
  void _hapusTugas(DocumentReference reference) {
    reference.delete();
  }

  @override
  void dispose() {
    _tugasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Silakan login terlebih dahulu'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        toolbarHeight: 65,
        title: const Text(
          'Todo List App',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () => _auth.signOut(),
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Input tugas
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tugasController,
                    decoration: InputDecoration(
                      hintText: 'Tambahkan tugas anda...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onSubmitted: (_) => _tambahTugas(),
                  ),
                ),
                IconButton(
                  onPressed: _tambahTugas,
                  icon: const Icon(
                    Icons.add_circle,
                    color: Colors.blue,
                    size: 35,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Daftar Tugas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Menampilkan daftar tugas dari Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(user.uid)
                    .collection('todos')
                    .orderBy(
                      'createdAt',
                      descending: true,
                    )
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Terjadi kesalahan mengambil tugas'),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('Tidak ada tugas'),
                    );
                  }

                  final todos = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      final todoData =
                          todo.data() as Map<String, dynamic>;

                      final isCompleted =
                          todoData['isCompleted'] == true;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          // Checkbox tugas
                          leading: Checkbox(
                            value: isCompleted,
                            onChanged: (value) {
                              _ubahStatus(
                                todo.reference,
                                value ?? false,
                              );
                            },
                          ),

                          // Nama tugas
                          title: Text(
                            todoData['task'] ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isCompleted
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),

                          // Tombol hapus
                          trailing: IconButton(
                            onPressed: () {
                              _hapusTugas(todo.reference);
                            },
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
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
    );
  }
}
