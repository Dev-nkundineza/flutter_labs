import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // A "stream" is like a river of data: new data keeps flowing in
    final studentsStream = FirebaseFirestore.instance
        .collection('students')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Registered Students')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: studentsStream,
        builder: (context, snapshot) {
          // Case 1: error
          if (snapshot.hasError) {
            return Center(child: Text('Something went wrong: ${snapshot.error}'));
          }
          // Case 2: still loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Case 3: no students yet
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No students yet. Add one!'));
          }
          // Case 4: show the list
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final student = docs[index].data();
              final String name = (student['name'] ?? '') as String;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
                  ),
                  title: Text(name),
                  subtitle: Text(
                    '${student['course']} • ${student['level']}\n${student['email']}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => docs[index].reference.delete(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}