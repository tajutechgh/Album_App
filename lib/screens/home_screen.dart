import 'package:flutter/material.dart';
import 'package:album_app/models/album.dart';
import 'package:album_app/services/api_service.dart';

class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  late Future<List<Album>>  futureAlbums;
  final TextEditingController titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    refreshAlbums();
  }

  void refreshAlbums() {
    setState(() {
      futureAlbums = ApiService.fetchAlbums();
    });
  }

  // creating and editing dialog function
  void showAlbumDialog({Album? album}) {

    titleController.text = album?.title?? " ";

    showDialog(context: context, builder: (context) {
        return AlertDialog(
          title: Text(album == null ? 'Add Album' : 'Edit Album'),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              TextField(
                controller: titleController,

                decoration: const InputDecoration(labelText: 'Title', hintText: 'Enter album title'),
              ),
            ],
          ),

          actions: [
            ElevatedButton(
              onPressed: Navigator.of(context).pop,

              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {

                final title = titleController.text.trim();

                if (title.isEmpty) return;

                if (album == null) {

                  await ApiService.createAlbum(

                    Album(userId: 1, id: 101, title: title),
                  );

                } else {

                  await ApiService.updateAlbum(

                    album.id,

                    Album(userId: album.userId, id: album.id, title: title),
                  );
                }

                if (mounted) {

                  Navigator.of(context).pop();

                  refreshAlbums();
                }
              },

              child: Text(album == null ? 'Save' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  // deleting function
  Future<void> deleteAlbum(int id) async {

    await ApiService.deleteAlbum(id);

    refreshAlbums();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Album List",
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.pinkAccent,
      ),

      body: FutureBuilder<List<Album>>(
        future: futureAlbums,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {

            return const Center(child: CircularProgressIndicator());

          } else if (snapshot.hasError) {

            return Center(child: Text('Error: ${snapshot.error}'));

          } else if (snapshot.data == null || snapshot.data!.isEmpty) {

            return const Center(child: Text('No albums found'));

          } else {

            final albums = snapshot.data!;

            return ListView.builder(
              itemCount: albums.length,

              itemBuilder: (context, index) {

                final album = albums[index];

                return Card(

                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

                  child: ListTile(

                    title: Text(album.title),

                    trailing: Row(

                      mainAxisSize: MainAxisSize.min,

                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.green),

                          onPressed: () {
                             showAlbumDialog(album: album);
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),

                          onPressed: () {
                             deleteAlbum(album.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),

      floatingActionButton: FloatingActionButton(

        onPressed: (){
          showAlbumDialog();
        },

        tooltip: "Add Album",

        child: Icon(Icons.add),
      ),
    );
  }
}
