import 'package:flutter/material.dart';
import 'package:spotify/service/spotify_service.dart';
import 'package:spotify/view/datalhes_page.dart'; // Mantido como no seu código

class BuscaMusicaPage extends StatefulWidget {
  const BuscaMusicaPage({super.key});

  @override
  State<BuscaMusicaPage> createState() => _BuscaMusicaPageState();
}

class _BuscaMusicaPageState extends State<BuscaMusicaPage> {
  // Variável para guardar o que o usuário digitou
  String? _termoBusca;
  final _spotifyService = SpotifyService();
  // Controller para o campo de texto
  final _searchController = TextEditingController();

  // Variável para controlar o estado do botão
  bool _botaoEstaDesabilitado = true;

  @override
  void initState() {
    super.initState();
    // Adiciona um "ouvinte" que será chamado sempre que o texto mudar
    _searchController.addListener(() {
      setState(() {
        // Habilita ou desabilita o botão baseado se o texto está vazio
        _botaoEstaDesabilitado = _searchController.text.isEmpty;
      });
    });
  }

  @override
  void dispose() {
    _searchController
        .dispose(); // Descarta o controller para evitar vazamento de memória
    super.dispose();
  }

  // Função para iniciar a busca
  void _buscar() {
    // Verifica se o campo não está vazio antes de atualizar o estado
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _termoBusca = _searchController.text;
      });
      FocusScope.of(context).unfocus(); //Esconde teclado
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Buscar Música", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: <Widget>[
            // Campo de Texto para a busca
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Digite o nome da música ou artista",
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green),
                ),
              ),
              keyboardType: TextInputType.text,
              style: TextStyle(color: Colors.white, fontSize: 18),
              // mudança aqui
              onSubmitted: (value) => _botaoEstaDesabilitado ? null : _buscar(),
            ),
            SizedBox(height: 10),
            // Botão para buscar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _botaoEstaDesabilitado ? null : _buscar,
                icon: Icon(Icons.search),
                label: Text("Buscar"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, 
                  disabledBackgroundColor:
                      Colors.grey[800], 
                  foregroundColor: Colors.white, 
                ),
              ),
            ),
            // Widget que constrói a tela
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                // A chamada da API só acontece se _termoBusca não for nulo/vazio
                future: (_termoBusca != null && _termoBusca!.isNotEmpty)
                    ? _spotifyService.buscaMusica(_termoBusca!)
                    : null,
                builder: (context, snapshot) {
                  // Controla o que é exibido em cada estado da requisição
                  switch (snapshot.connectionState) {
                    case ConnectionState.waiting:
                    case ConnectionState.none:
                      // Enquanto espera, mostra um indicador de progresso
                      if (_termoBusca != null && _termoBusca!.isNotEmpty) {
                        return Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.green,
                            ),
                            strokeWidth: 5.0,
                          ),
                        );
                      }
                      return Container(); // Se não buscou nada, fica vazio
                    default:
                      if (snapshot.hasError) {
                        // Se deu erro, chama a função que exibe o erro
                        return _exibeErro(context, snapshot);
                      } else {
                        // Se deu certo, chama a função que exibe os resultados
                        return _exibeResultados(context, snapshot);
                      }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget para exibir a LISTA de músicas encontradas
Widget _exibeResultados(BuildContext context, AsyncSnapshot snapshot) {
  // Extrai a lista de items (músicas) dos dados recebidos no snapshot.
  final List items = snapshot.data?['items'] ?? [];

  if (items.isEmpty) {
    return Center(
      child: Text(
        "Nenhum resultado encontrado.",
        style: TextStyle(color: Colors.white, fontSize: 18),
      ),
    );
  }

  return ListView.builder(
    padding: EdgeInsets.only(top: 10.0),
    itemCount: items.length,
    itemBuilder: (context, index) {
      // Pega os dados da música específica para o item atual da lista
      final track = items[index];
      final imageUrl = track['album']['images'].isNotEmpty
          ? track['album']['images'][0]['url'] //Pega url da primeira imagem[0]
          : null;
      final artistName =
          track['artists']
              .isNotEmpty //Pega nome do artista
          ? track['artists'][0]['name']
          : 'Artista desconhecido';

      return Card(
        color: Colors.grey[900],
        child: ListTile(
          leading: imageUrl != null
              ? Image.network(
                  imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                )
              : Icon(Icons.music_note, color: Colors.white, size: 50),
          title: Text(
            track['name'],
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(artistName, style: TextStyle(color: Colors.white70)),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                // Nomes mantidos como no seu código: DetalhesPage e DetalheType
                builder: (context) =>
                    DetalhesPage(id: track['id'], type: DetalheType.track),
              ),
            );
          },
        ),
      );
    },
  );
}

/// Widget para exibir uma mensagem de erro
Widget _exibeErro(BuildContext context, AsyncSnapshot snapshot) {
  return Padding(
    padding: EdgeInsets.only(top: 20.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error, color: Colors.redAccent, size: 40),
        SizedBox(height: 10),
        Text(
          'Ocorreu um erro ao buscar as músicas.',
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 6),
        Text(
          'Verifique sua conexão ou tente novamente mais tarde.',
          style: TextStyle(color: Colors.white70, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
