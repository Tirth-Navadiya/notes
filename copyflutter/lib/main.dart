import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Notes",
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {

  List<Map<String,String>> notes = [];

  TextEditingController titleController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("notes", jsonEncode(notes));
  }

  Future<void> loadNotes() async {

    final prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("notes");

    if(data != null){

      List decoded = jsonDecode(data);

      notes = decoded.map((e)=>Map<String,String>.from(e)).toList();

      setState(() {});
    }
  }

  void addNote(){

    if(titleController.text.isEmpty || noteController.text.isEmpty){
      return;
    }

    setState(() {
      notes.add({
        "title":titleController.text,
        "note":noteController.text
      });
    });

    saveNotes();

    titleController.clear();
    noteController.clear();
  }

  void deleteNote(int index){

    setState(() {
      notes.removeAt(index);
    });

    saveNotes();
  }

  void editNote(int index){

    titleController.text = notes[index]["title"]!;
    noteController.text = notes[index]["note"]!;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Note"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: "Title"),
            ),

            SizedBox(height:10),

            TextField(
              controller: noteController,
              decoration: InputDecoration(labelText: "Note"),
            ),

          ],
        ),
        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: (){

              setState(() {

                notes[index] = {
                  "title":titleController.text,
                  "note":noteController.text
                };

              });

              saveNotes();

              titleController.clear();
              noteController.clear();

              Navigator.pop(context);
            },
            child: Text("Update"),
          )

        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    List colors = [
      Color(0xffFF9F9F),
      Color(0xffFFD37A),
      Color(0xff7AE582),
      Color(0xff7AD7FF),
      Color(0xffD6A4FF)
    ];

    return Scaffold(

      body: Container(

        decoration: BoxDecoration(

          gradient: LinearGradient(

            colors: [
              Color(0xff1F1C2C),
              Color(0xff928DAB)
            ],

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

        ),

        child: SafeArea(

          child: Padding(

            padding: EdgeInsets.all(20),

            child: Column(

              children: [

                Text(
                  "My Notes",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),

                SizedBox(height:25),

                Container(

                  padding: EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(

                    children: [

                      TextField(

                        controller: titleController,

                        decoration: InputDecoration(
                          hintText: "Title",
                          prefixIcon: Icon(Icons.title),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none
                          ),
                        ),

                      ),

                      SizedBox(height:12),

                      TextField(

                        controller: noteController,

                        decoration: InputDecoration(
                          hintText: "Write your note...",
                          prefixIcon: Icon(Icons.notes),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none
                          ),
                        ),

                      ),

                      SizedBox(height:15),

                      SizedBox(

                        width: double.infinity,

                        child: ElevatedButton(

                          onPressed: addNote,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: EdgeInsets.symmetric(vertical:16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),

                          child: Text(
                            "Add Note",
                            style: TextStyle(fontSize:16),
                          ),

                        ),

                      )

                    ],
                  ),

                ),

                SizedBox(height:20),

                Expanded(

                  child: notes.isEmpty

                      ? Center(
                          child: Text(
                            "No notes yet",
                            style: TextStyle(fontSize:18),
                          ),
                        )

                      : ListView.builder(

                          itemCount: notes.length,

                          itemBuilder: (context,index){

                            return Container(

                              margin: EdgeInsets.only(bottom:12),

                              decoration: BoxDecoration(
                                color: colors[index % colors.length],
                                borderRadius: BorderRadius.circular(18),
                              ),

                              child: ListTile(

                                title: Text(
                                  notes[index]["title"]!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),

                                subtitle: Text(
                                  notes[index]["note"]!,
                                  style: TextStyle(color: Colors.black87),
                                ),

                                trailing: IconButton(
                                  icon: Icon(Icons.delete,color: Colors.red),
                                  onPressed: (){
                                    deleteNote(index);
                                  },
                                ),

                                onTap: (){
                                  editNote(index);
                                },

                              ),

                            );

                          }

                      ),

                )

              ],
            ),

          ),

        ),

      ),

    );
  }
}