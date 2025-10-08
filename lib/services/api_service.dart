import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:album_app/models/album.dart';

class ApiService {

  static const String baseUrl = "https://jsonplaceholder.typicode.com/albums";

  // GET all albums
  static Future<List<Album>> fetchAlbums() async {

    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {

      List body = jsonDecode(response.body);

      return body.map((e) => Album.fromJson(e)).toList();

    } else {

      throw Exception('Failed to load albums');
    }
  }

  // POST create new album
  static Future<Album> createAlbum(Album album) async {

    final response = await http.post(

      Uri.parse(baseUrl),

      headers: {'Content-Type': 'application/json; charset=UTF-8'},

      body: jsonEncode(album.toJson()),

    );

    if (response.statusCode == 201) {

      return Album.fromJson(jsonDecode(response.body));

    } else {

      throw Exception('Failed to create album');
    }
  }

  // PUT update album
  static Future<Album> updateAlbum(int id, Album album) async {

    final response = await http.put(

      Uri.parse('$baseUrl/$id'),

      headers: {'Content-Type': 'application/json; charset=UTF-8'},

      body: jsonEncode(album.toJson()),
    );

    if (response.statusCode == 200) {

      return Album.fromJson(jsonDecode(response.body));

    } else {

      throw Exception('Failed to update album');
    }
  }

  // DELETE post
  static Future<void> deleteAlbum(int id) async {

    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {

      throw Exception('Failed to delete album');
    }
  }
}
