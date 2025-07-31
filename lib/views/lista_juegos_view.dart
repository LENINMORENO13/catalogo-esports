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
  final TextEditingController jugadorDestacadoCrtl = TextEditingController();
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
                String juego = juegoMap['juegos'] ?? 'Sin nombre';
                String genero = juegoMap['genero'] ?? 'Sin genero';
                String plataforma = juegoMap['plataforma'] ?? 'Sin plataforma';
                String jugadorDestacado = juegoMap['jugadorDestacado'] ?? 'Sin jugador destacado';
                String imagenUrl = juegoMap['imagenUrl'] ?? 'Sin iamgen';

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12), // bordes redondeados
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          juego,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          genero,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          plataforma,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          jugadorDestacado,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Image(image: NetworkImage('https://blog.logomyway.com/wp-content/uploads/2021/01/fortnite-logo-1024x324.jpg')),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () {
                                mostrarDialogoAgregar(context, id: juegoId);
                              },
                              icon: const Icon(Icons.update),
                              color: Colors.blue,            // color azul para actualizar
                              tooltip: 'Actualizar juego',  // ayuda visual
                              splashRadius: 24,
                            ),
                            IconButton(
                              onPressed: () {
                                firestoreService.eliminarJuego(juegoId);
                              },
                              icon: const Icon(Icons.delete),
                              color: Colors.red,             // rojo para eliminar
                              tooltip: 'Eliminar juego',
                              splashRadius: 24,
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
        },
        backgroundColor: Colors.green,  // verde para agregar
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
                    hintText: 'Ingrese el nombre del juego',
                  ),
                ),
                TextField(
                  controller: generoCrtl,
                  decoration: const InputDecoration(
                    hintText: 'Ingrese el genero del juego',
                  ),
                ),
                TextField(
                  controller: plataformaCrtl,
                  decoration: const InputDecoration(
                    hintText: 'Ingrese la plataforma del juego',
                  ),
                ),
                TextField(
                  controller: jugadorDestacadoCrtl,
                  decoration: const InputDecoration(
                    hintText: 'Ingrese el jugador destacado del juego',
                  ),
                ),
                TextField(
                  controller: imagenUrlCrtl,
                  decoration: const InputDecoration(
                    hintText: 'Ingrese la imagen del juego',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () async {
                final textoJuego = juegoCrtl.text.trim();
                final textoGenero = generoCrtl.text.trim();
                final plataforma = plataformaCrtl.text.trim();
                final jugadorDestacado = jugadorDestacadoCrtl.text.trim();
                final imagenUrl = imagenUrlCrtl.text.trim();
                if (textoJuego.isEmpty) return;
                if (textoGenero.isEmpty) return;
                if (plataforma.isEmpty) return;
                if (jugadorDestacado.isEmpty) return;
                if (imagenUrl.isEmpty) return;

                if (id == null) {
                  firestoreService.agregarJuego(textoJuego, textoGenero, plataforma, jugadorDestacado, imagenUrl);
                } else {
                  await firestoreService.actualizarJuego(id, textoJuego);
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
