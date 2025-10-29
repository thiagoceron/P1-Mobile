import 'package:flutter/material.dart';
import 'package:spotify/view/busca_album_page.dart';
import 'package:spotify/view/busca_musica_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // O tema escuro/preto
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/imgs/logo2.png', 
              fit: BoxFit.contain,
              height: 40,
            ),
          ],
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(20.0), 
        child: Column(
          children: <Widget>[
            SizedBox(height: 20), // Um espaço no topo
            // Botão para Buscar Música 
            GestureDetector(
              child: Row(
                children: <Widget>[
                  Icon(Icons.music_note, color: Colors.white, size: 50.0),
                  SizedBox(width: 30),
                  Text(
                    "Buscar Música",
                    style: TextStyle(color: Colors.white, fontSize: 20.0),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BuscaMusicaPage()),
                );
              },
            ),
            SizedBox(height: 30),
            //Botão para Buscar Álbum
            GestureDetector(
              child: Row(
                children: <Widget>[
                  Icon(Icons.album, color: Colors.white, size: 50.0),
                  SizedBox(width: 30),
                  Text(
                    "Buscar Álbum",
                    style: TextStyle(color: Colors.white, fontSize: 20.0),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BuscaAlbumPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
