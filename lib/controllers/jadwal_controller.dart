import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jadwal.dart';

class JadwalService {
  // untuk emulator Android Studio
  final String baseUrl = 'http://10.0.2.2:8000/api/jadwal';

  final Map<String, String> headers = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  Future<List<Jadwal>> getJadwal() async {
    final response = await http.get(Uri.parse(baseUrl), headers: headers);
    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Jadwal.fromJson(data)).toList();
    } else {
      throw Exception('Gagal memuat jadwal: ${response.statusCode}');
    }
  }

  Future<Jadwal> createJadwal(Jadwal jadwal) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: headers,
      body: json.encode(jadwal.toJson()),
    );
    if (response.statusCode == 201) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception(
          'Gagal menyimpan jadwal: ${response.statusCode} ${response.body}');
    }
  }

  Future<Jadwal> updateJadwal(int id, Jadwal jadwal) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: headers,
      body: json.encode(jadwal.toJson()),
    );
    if (response.statusCode == 200) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception(
          'Gagal mengubah jadwal: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> deleteJadwal(int id) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/$id'), headers: headers);
    if (response.statusCode != 204) {
      throw Exception('Gagal menghapus jadwal: ${response.statusCode}');
    }
  }
}