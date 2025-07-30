import 'package:catalogo_esports_app/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ListaJuegosView extends StatefulWidget {
  const ListaJuegosView({super.key});

  @override
  State<ListaJuegosView> createState() => _ListaJuegosViewState();
}

class _ListaJuegosViewState extends State<ListaJuegosView> {
  final FirestoreService firestoreService = FirestoreService();
  final TextEditingController juegoCrtl = TextEditingController();
  final TextEditingController generoCrtl = TextEditingController();
  final TextEditingController plataformaCrtl = TextEditingController();
  final TextEditingController juegadorDestacadoCrtl = TextEditingController();
  final TextEditingController imagenUrlCrtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de juegos')),
      body: StreamBuilder(
        stream: firestoreService.obtenerJuegos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Text('Error al cargar los datos');
          }
          if (snapshot.hasData) {
            List listadeJuegos = snapshot.data!.docs;
            return GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.75,
              ),
              itemCount: listadeJuegos.length,
              itemBuilder: (context, index) {
                DocumentSnapshot juegoSnapshot = listadeJuegos[index];
                String juegoId = juegoSnapshot.id;
                Map<String, dynamic> juegoMap =
                    juegoSnapshot.data() as Map<String, dynamic>;
                String juego = juegoMap['juegos'];
                String genero = juegoMap['genero'];
                String plataforma = juegoMap['plataforma'];
                String juegadorDestacado = juegoMap['juegadorDestacado'];
                String imagenUrl = juegoMap['imagenUrl'] ?? '';
                
                return Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          juego,
                          style: const TextStyle(fontWeight: FontWeight.bold)
                        ),
                        Text(genero,
                        style:  const TextStyle(fontWeight: FontWeight.bold)
                        ),
                        Text(plataforma,
                        style: TextStyle(fontWeight: FontWeight.bold)
                        ),
                        Text(juegadorDestacado,
                        style: const TextStyle(fontWeight: FontWeight.bold)
                        ),
                        Image.network(
                          imagenUrl,
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () {
                                mostrarDialogoAgregar(context, id: juegoId);
                              },
                              icon: const Icon(Icons.add),
                            ),
                            IconButton(
                              onPressed: () {
                                firestoreService.eliminarJuego(juegoId);
                              },
                              icon: const Icon(Icons.delete),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          mostrarDialogoAgregar(context);
          //Aqui se abira el dialogo apra agregar nuevos jeugos
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void mostrarDialogoAgregar(BuildContext context, {String? id}) {
    if (id != null) {}

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar juego'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: juegoCrtl,
                  decoration: const InputDecoration(
                    hintText: ('Ingrese el nombre del juego'),
                  ),
                ),
                TextField(
                  controller: generoCrtl,
                  decoration: InputDecoration(
                    hintText: ('Ingrese el genero del juego')
                  ),
                ),
                TextField(
                  controller: plataformaCrtl,
                  decoration: InputDecoration(
                    hintText: ('Ingrese la plataforma del juego')
                  ),
                ),
                TextField(
                  controller: juegadorDestacadoCrtl,
                  decoration: InputDecoration(
                    hintText: ('Ingrese el jugador destacado del juego')
                  ),
                ),
                TextField(
                  controller: imagenUrlCrtl,
                  decoration: InputDecoration(
                    hintText: ('Ingrese la imagen del juego')
                  ),
                )
              ],
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                final textoJuego = juegoCrtl.text.trim();
                final textoGenero = generoCrtl.text.trim();
                final plataforma = plataformaCrtl.text.trim();
                final jugadorDestacado = juegadorDestacadoCrtl.text.trim();
                final imagenUrl = imagenUrlCrtl.text.trim();
                if (textoJuego.isEmpty) return;
                if (textoGenero.isEmpty) return;
                if (plataforma.isEmpty) return;
                if (jugadorDestacado.isEmpty) return;
                if (imagenUrl.isEmpty) return;

                if (id == null) {
                  firestoreService.agregarJuego(textoJuego, textoGenero, plataforma, jugadorDestacado, imagenUrl);
                } else {
                  firestoreService.actualizarJuego(id, textoJuego);
                }
                juegoCrtl.clear();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: Text(id == null ? 'Agregar' : 'Actualizar'),
            ),
          ],
        );
      },
    );
  }
}
