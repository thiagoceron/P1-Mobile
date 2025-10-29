import 'package:flutter/material.dart';
import 'package:spotify/service/spotify_service.dart';
import 'package:spotify/view/datalhes_page.dart';

class BuscaAlbumPage extends StatefulWidget {
  const BuscaAlbumPage({super.key});

  @override
  State<BuscaAlbumPage> createState() => _BuscaAlbumPageState();
}

class _BuscaAlbumPageState extends State<BuscaAlbumPage> {
  String? _termoBusca;
  final _spotifyService = SpotifyService();
  final _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  // Função para iniciar a busca
  void _buscar() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _termoBusca = _searchController.text;
      });
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Buscar Álbuns", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            // Função para fechar a tela atual e voltar para a anterior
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
            TextField(
              controller: _searchController, // Associa o controlador ao campo
              decoration: InputDecoration(
                labelText: "Digite o nome do artista",
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green),
                ),
              ),
              style: TextStyle(color: Colors.white, fontSize: 18),
              onSubmitted: (value) => _botaoEstaDesabilitado ? null : _buscar(),
            ),
            SizedBox(height: 10),
            // Botão de busca.
            SizedBox(
              width: double
                  .infinity, // Faz o botão ocupar toda a largura disponível
              child: ElevatedButton.icon(
                onPressed: _botaoEstaDesabilitado ? null : _buscar,
                icon: Icon(Icons.search),
                label: Text("Buscar"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  disabledBackgroundColor: Colors.grey[800],
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            // Widget que ocupa todo o espaço restante na coluna, onde os resultados serão exibidos
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: (_termoBusca != null && _termoBusca!.isNotEmpty)
                    ? _spotifyService.buscaAlbum(_termoBusca!)
                    : null,
                builder: (context, snapshot) {
                  switch (snapshot.connectionState) {
                    case ConnectionState
                        .waiting: // Enquanto os dados estão sendo carregados
                    case ConnectionState
                        .none: // Estado inicial, antes de qualquer busca
                      if (_termoBusca != null && _termoBusca!.isNotEmpty) {
                        // Se uma busca foi iniciada, mostra um indicador de progresso circular
                        return Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.green,
                            ),
                            strokeWidth: 5.0,
                          ),
                        );
                      }
                      // Se nenhuma busca foi feita, mostra um container vazio
                      return Container();
                    default:
                      if (snapshot.hasError) {
                        // Se ocorreu um erro, exibe uma mensagem de erro
                        return _exibeErro(context, snapshot);
                      } else {
                        // Se os dados foram recebidos com sucesso, chama o widget para exibir os resultados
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

// Widget para exibir a LISTA de álbuns encontrados em formato de grade e ordenados por data
Widget _exibeResultados(BuildContext context, AsyncSnapshot snapshot) {
  // Extrai a lista de items (álbuns) dos dados recebidos no snapshot
  final List items = snapshot.data?['items'] ?? [];

  // Se a lista de álbuns estiver vazia após a busca, mostra uma mensagem
  if (items.isEmpty) {
    return Center(
      child: Text(
        "Nenhum álbum encontrado para este artista.",
        style: TextStyle(color: Colors.white, fontSize: 18),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Ordena a lista de álbuns. O sort modifica a lista diretamente
  items.sort((a, b) {
    final String dateA = a['release_date'] ?? '';
    final String dateB = b['release_date'] ?? '';
    // funciona para ordenar do mais novo para o mais antigo
    return dateB.compareTo(dateA);
  });

  // Constrói uma grade de itens
  return GridView.builder(
    padding: EdgeInsets.all(10.0),
    // Define o layout da grade
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2, //grade terá 2 colunas
      crossAxisSpacing: 10, // Espaçamento horizontal entre os itens
      mainAxisSpacing: 10, // Espaçamento vertical entre os itens
      childAspectRatio: 0.8, // Proporção dos itens (largura / altura)
    ),
    itemCount: items.length, // O número total de itens na grade
    itemBuilder: (context, index) {
      final album = items[index];
      final imageUrl = album['images'].isNotEmpty
          ? album['images'][0]['url']
          : null;
      // Pega a data de lançamento e extrai apenas os 4 primeiros caracteres (o ano)
      final releaseYear = album['release_date']?.substring(0, 4) ?? '';

      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetalhesPage(
                id: album['id'], // Passa o ID do álbum para a próxima tela.
                type: DetalheType
                    .album, // Informa que o tipo de detalhe é um álbum.
              ),
            ),
          );
        },
        // O Card é o container visual para cada álbum.
        child: Card(
          color: Colors.grey[900],
          clipBehavior: Clip
              .antiAlias, // Garante que a imagem não "vaze" das bordas arredondadas do Card
          // Organiza o conteúdo do Card em uma coluna (imagem em cima, texto embaixo)
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover, // Faz a imagem cobrir todo o espaço
                      )
                    // Se não houver imagem, mostra um container cinza com um ícone
                    : Container(
                        color: Colors.grey[800],
                        child: Center(
                          child: Icon(
                            Icons.album,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // Alinha os textos à esquerda
                  children: [
                    Text(
                      album['name'],
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1, // Limita o texto a uma única linha
                      overflow: TextOverflow
                          .ellipsis, // Adiciona "..." se o texto for muito longo para caber
                    ),
                    SizedBox(height: 4),
                    // Ano de lançamento
                    Text(
                      "Lançado em: $releaseYear",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Função para exibir uma mensagem de erro genérica caso a chamada à API falhe
Widget _exibeErro(BuildContext context, AsyncSnapshot snapshot) {
  return Center(
    child: Text(
      "Ocorreu um erro ao buscar os dados.\nTente novamente mais tarde.",
      style: TextStyle(color: Colors.red, fontSize: 18),
      textAlign: TextAlign.center,
    ),
  );
}
