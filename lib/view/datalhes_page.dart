import 'package:flutter/material.dart';
import 'package:spotify/service/spotify_service.dart';

// Enum para definir dos tipos de detalhes que esta página pode exibir
enum DetalheType { track, album }

class DetalhesPage extends StatefulWidget {
  // O ID da música ou álbum a ser buscado na API
  final String id;
  // O tipo de conteúdo que estamos buscando (música ou álbum)
  final DetalheType type;

  // Construtor que exige que um 'id' e um 'type' sejam fornecidos ao criar a página
  const DetalhesPage({super.key, required this.id, required this.type});

  @override
  State<DetalhesPage> createState() => _DetalhesPageState();
}

class _DetalhesPageState extends State<DetalhesPage> {
  final SpotifyService _spotifyService = SpotifyService();
  late Future<Map<String, dynamic>> _detalhesFuture;

  @override
  void initState() {
    super.initState();
    // Inicia a busca pelos detalhes assim que a tela é aberta
    // Qual método do serviço chamar com base no 'type' recebido
    _detalhesFuture = widget.type == DetalheType.track
        ? _spotifyService.datalhesMusicas(widget.id)
        : _spotifyService.datalhesAlbum(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Detalhes", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          // Ação para fechar a tela atual e voltar para a anterior
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detalhesFuture,
        // O 'builder' é uma função que reconstrói a UI com base no estado do Future
        builder: (context, snapshot) {
          // Enquanto os dados estão sendo carregados, mostra um indicador de progresso
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar detalhes: ${snapshot.error}',
                style: TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'Nenhum detalhe encontrado.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Se tudo deu certo, armazena os dados em uma variável
          final data = snapshot.data!;
          // Decide qual layout construir com base no tipo (música ou álbum)
          return widget.type == DetalheType.track
              ? _construirMusicaDetalhes(data)
              : _construirAlbumDetalhes(data);
        },
      ),
    );
  }

  // widget para os detalhes de uma MÚSICA
  Widget _construirMusicaDetalhes(Map<String, dynamic> track) {
    final imageUrl = track['album']['images'].isNotEmpty
        ? track['album']['images'][0]['url']
        : null;
    // Mapeia a lista de artistas e junta os nomes com ", "
    final artists = (track['artists'] as List)
        .map((artist) => artist['name'])
        .join(', ');
    // Converte a duração de milissegundos para um formato "MM:SS"
    final duration = Duration(milliseconds: track['duration_ms']);
    final durationString =
        "${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
    // Pega o valor da popularidade da música (um número de 0 a 100).
    final popularity = track['popularity'] ?? 0;

    // SingleChildScrollView permite que a coluna seja rolável se o conteúdo for muito grande
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (imageUrl != null)
            Image.network(imageUrl, height: 300, width: 300, fit: BoxFit.cover),
          SizedBox(height: 20),
          Text(
            track['name'],
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            artists,
            style: TextStyle(color: Colors.grey[400], fontSize: 18),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Divider(color: Colors.grey[800]), // Linha divisória
          ListTile(
            leading: Icon(Icons.album, color: Colors.white),
            title: Text('Álbum', style: TextStyle(color: Colors.grey[400])),
            subtitle: Text(
              track['album']['name'],
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          ListTile(
            leading: Icon(Icons.timer_outlined, color: Colors.white),
            title: Text('Duração', style: TextStyle(color: Colors.grey[400])),
            subtitle: Text(
              durationString,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          // Popularidade
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Popularidade', style: TextStyle(color: Colors.grey[400])),
                SizedBox(height: 8),
                // Barra de progresso linear
                LinearProgressIndicator(
                  value:
                      popularity /
                      100.0, // Converte o valor de 0-100 para a escala de 0.0-1.0
                  backgroundColor: Colors.grey[800],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  minHeight: 6, // Deixa a barra um pouco mais grossa
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget para os detalhes de um ÁLBUM
  Widget _construirAlbumDetalhes(Map<String, dynamic> album) {
    final imageUrl = album['images'].isNotEmpty
        ? album['images'][0]['url']
        : null;
    final artists = (album['artists'] as List)
        .map((artist) => artist['name'])
        .join(', ');
    final releaseYear = album['release_date']?.substring(0, 4) ?? '';
    final tracks = album['tracks']['items'] as List;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                if (imageUrl != null)
                  Image.network(
                    imageUrl,
                    height: 250,
                    width: 250,
                    fit: BoxFit.cover,
                  ),
                SizedBox(height: 20),
                Text(
                  album['name'],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  '$artists • $releaseYear',
                  style: TextStyle(color: Colors.grey[400], fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Divider(color: Colors.grey[800]),
          SizedBox(height: 10),
          Text(
            'Músicas (${album['total_tracks']})',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          // Lista as músicas do álbum
          // O operador '...' (spread) "despeja" os widgets da lista gerada pelo .map()
          // diretamente dentro da Column, como se tivessem sido escritos um a um
          ...tracks.map(
            (track) {
              // Para cada música na lista, cria um ListTile
              return ListTile(
                leading: Text(
                  '${track['track_number']}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 16),
                ),
                title: Text(
                  track['name'],
                  style: TextStyle(color: Colors.white),
                ),
                dense: true, // Deixa o ListTile mais compacto
              );
            },
          ).toList(), // Transforma o resultado do .map() em uma lista de widgets
        ],
      ),
    );
  }
}
