import 'package:flutter/material.dart';
import 'package:note_app/database/notes_database.dart' show NotesDatabase;
import 'package:note_app/screens/note_card.dart';
import 'package:note_app/screens/note_dialog.dart';


class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {

  //to fetch the notes from the database and store them in this list and used because we will have dynamic screens
  List<Map<String, dynamic>> notes = [];

  @override
  //to bring the notes from the database when the screen is loaded
  void initState() {
    super.initState();
    fetchNotes();
  }


  Future<void> fetchNotes() async {
    final fetchNotes = await NotesDatabase.instance.getNotes();
    setState(() {
      notes = fetchNotes;
    });
  }

  final List<Color> noteColors = [
    Colors.white,
    Colors.yellow[100]!,
    Colors.green[100]!,
    Colors.blue[100]!,
    Colors.purple[100]!,
    Colors.orange[100]!,
  ];

  void showNoteDialog({int? id, String? title, String? content, int colorIndex = 0}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return NoteDialog(
          colorIndex: colorIndex,
          noteColors: noteColors,
          noteId: id,
          title: title,
          content: content,
          onNoteSaved: (newTitle, newDescription, currentDate, selectedColorIndex) async{
            if (id == null){
              await NotesDatabase.instance.addNote(
                newTitle,
                newDescription,
                currentDate,
                selectedColorIndex
              );
            }
            else{
              await NotesDatabase.instance.updateNote(
                newTitle,
                newDescription,
                currentDate,
                selectedColorIndex,
                id
              );
            }
            fetchNotes();
          },
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Notes',
        style: TextStyle(
          color: Colors.black,
          fontSize: 28,
          fontWeight: FontWeight.w500
        ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          showNoteDialog();
        },
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: notes.isEmpty ? 
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_alt_outlined,
            size: 80,
            color: Colors.grey[600],
            ),
            const SizedBox(height: 20),
            Text('No notes yet',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[400],
              fontWeight: FontWeight.w500
            ),
            )
          ],
        )
      )
      :
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85
          ),
          itemCount: notes.length,
           itemBuilder: (context, index){
            final note = notes[index];
            return NoteCard(
              note: note,
              onDelete: () async {
                await NotesDatabase.instance.deleteNote(note['id']);
                fetchNotes();
              },
              onTap: (){
                showNoteDialog(
                  id: note['id'],
                  title: note['title'],
                  content: note['description'],
                  colorIndex: note['color']
                );
              },
              noteColors: noteColors,
            );
           })
      )
    );
  }
}