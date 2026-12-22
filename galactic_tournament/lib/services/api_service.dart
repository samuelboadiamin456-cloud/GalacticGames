import 'dart:convert';
import 'package:galactic_tournament/models/user_model.dart';
import 'package:galactic_tournament/models/tournament_model.dart';
import 'package:galactic_tournament/models/game_model.dart';
import 'package:galactic_tournament/services/api_service.dart';
import 'package:provider_of_go_router/go_router.dart';
import 'package:http/http.dart' as http;

const _baseUrl = 'http://10.0.2.2:3000/api';

/// Auth API
Future<Map<String, dynamic>> register(String email, String password) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/auth/register'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'email': email, 'password': password}),
  );
  return json.decode(res.body);
}

Future<Map<String, dynamic>> login(String email, String password) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/auth/login'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'email': email, 'password': password}),
  );
  return json.decode(res.body);
}

User? getCurrentUser() {
  final token = _readToken();
  if (token == null) return null;
  final res = http.get(
    Uri.parse('$_baseUrl/auth/profile'),
    headers: {'Authorization': 'Bearer $token'},
  );
  // NOTE: http.get returns Future<Response>, need to handle
  return null; // placeholder
}

Future<void> logout() async {
  await http.post(Uri.parse('$_baseUrl/auth/logout'));
}

/// Tournament API
Future<List<Tournament>> listTournaments() async {
  final res = await http.get(Uri.parse('$_baseUrl/tournaments'));
  final List<dynamic> data = json.decode(res.body);
  return data.map((json) => Tournament.fromJson(json)).toList();
}

Future<Tournament> createTournament(
  String name,
  String game,
  String type,
  String format,
  int maxParticipants,
  String description,
) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/tournaments'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'name': name,
      'game': game,
      'type': type,
      'format': format,
      'maxParticipants': maxParticipants,
      'description': description,
    }),
  );
  return Tournament.fromJson(json.decode(res.body));
}

/// Game API
Future<List<Game>> listGames() async {
  final res = await http.get(Uri.parse('$_baseUrl/games'));
  final List<dynamic> data = json.decode(res.body);
  return data.map((json) => Game.fromJson(json)).toList();
}

/// Social API
Future<Map<String, dynamic>> initiateSocialAuth(String provider) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/social/initiate'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'provider': provider}),
  );
  return json.decode(res.body);
}

/// Game Launch API
Future<Map<String, dynamic>> launchGame(String exePath) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/game-launch/launch'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'exePath': exePath}),
  );
  return json.decode(res.body);
}

String? _readToken() {
  // Read token from secure storage or shared preferences
  return null;
}