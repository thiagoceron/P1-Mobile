import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class SpotifyService {
  final String _clientId = "3ddc08893e29436cb8e4657f981c3662";
  final String _clientSecret = "dc2bd804d32f4f90b4deed2205b01419";

  final String _authUrl =
      "https://accounts.spotify.com/api/token"; // URL usada para obter o token de acesso
  final String _baseUrl =
      "https://api.spotify.com/v1"; // URL base para os endpoints principais da API

  // Variável que guardará o token de acesso depois da autenticação
  String? _accessToken;

  //Responsável por autenticar com o Spotify e obter um token de acesso
  Future<void> _getAccessToken() async {
    try {
      // Envia uma requisição POST para o endpoint de autenticação do Spotify
      final response = await http.post(
        Uri.parse(_authUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_clientId:$_clientSecret'))}',
        },
        body: {'grant_type': 'client_credentials'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];
      } else {
        throw Exception('Erro de autenticação: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Erro de conexão. Verifique sua internet.');
    } catch (e) {
      rethrow;
    }
  }

  // Verifica se já existe um token válido
  // Caso não exista, ele chama o método _getAccessToken() para gerar um novo
  Future<String> _getValidToken() async {
    if (_accessToken == null) {
      await _getAccessToken();
    }
    return _accessToken!;
  }

  // Busca músicas pelo nome digitado (query)
  Future<Map<String, dynamic>> buscaMusica(String query) async {
    try {
      final token = await _getValidToken();

      // Monta a URL de busca 
      final uri = Uri.parse(
        '$_baseUrl/search?q=$query&type=track&limit=20&market=US',
      );

      // Faz a requisição GET com o token de acesso
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      // Se a resposta for bem-sucedida, retorna apenas a parte "tracks" do JSON
      if (response.statusCode == 200) {
        return json.decode(response.body)['tracks'];
      } else {
        throw Exception('Erro ao buscar músicas: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Erro de conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }

  // Busca os álbuns de um artista a partir do nome dele
  Future<Map<String, dynamic>> buscaAlbum(String artistName) async {
    try {
      final token = await _getValidToken();

      // Buscar o artista pelo nome e obter o ID dele
      final searchUri = Uri.parse(
        '$_baseUrl/search?q=$artistName&type=artist&limit=1&market=US',
      );
      final searchResponse = await http.get(
        searchUri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (searchResponse.statusCode != 200) {
        throw Exception('Erro ao buscar artista: ${searchResponse.statusCode}');
      }

      final searchData = json.decode(searchResponse.body);

      if (searchData['artists']['items'].isEmpty) {
        return {'items': []};
      }

      // Pega o ID do primeiro artista encontrado
      final artistId = searchData['artists']['items'][0]['id'];

      // Buscar os álbuns do artista usando o ID
      final albumsUri = Uri.parse(
        '$_baseUrl/artists/$artistId/albums?include_groups=album,single&limit=50&market=US',
      );
      final albumsResponse = await http.get(
        albumsUri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (albumsResponse.statusCode == 200) {
        return json.decode(albumsResponse.body);
      } else {
        throw Exception('Erro ao buscar álbuns: ${albumsResponse.statusCode}');
      }
    } on SocketException {
      throw Exception('Erro de conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }

  /// Busca informações detalhadas de uma música pelo ID
  Future<Map<String, dynamic>> datalhesMusicas(String trackId) async {
    try {
      final token = await _getValidToken();
      final uri = Uri.parse('$_baseUrl/tracks/$trackId?market=US');

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      // Se tudo der certo, retorna os detalhes da música
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Erro ao buscar detalhes da música: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw Exception('Erro de conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }


  /// Busca detalhes completos de um álbum a partir do seu ID
  Future<Map<String, dynamic>> datalhesAlbum(String albumId) async {
    try {
      final token = await _getValidToken();
      final uri = Uri.parse('$_baseUrl/albums/$albumId?market=US');
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      // Se a requisição for bem-sucedida, retorna o JSON com os dados do álbum
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Erro ao buscar detalhes do álbum: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw Exception('Erro de conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }
}
