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
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          'Catálogo eSports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF00C8FF),
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        centerTitle: true,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF00C8FF), width: 2.0),
        ),
      ),
      body: StreamBuilder(
        stream: firestoreService.obtenerJuegos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C8FF)),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Error al cargar los datos',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay juegos agregados',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          List listadeJuegos = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio:
                  0.75, // Ajuste final para resolver el desbordamiento
            ),
            itemCount: listadeJuegos.length,
            itemBuilder: (context, index) {
              DocumentSnapshot juegoSnapshot = listadeJuegos[index];
              String juegoId = juegoSnapshot.id;
              Map<String, dynamic> juegoMap =
                  juegoSnapshot.data() as Map<String, dynamic>;

              String juego = juegoMap['juegos'] ?? 'Sin nombre';
              String genero = juegoMap['genero'] ?? 'Sin género';
              String plataforma = juegoMap['plataforma'] ?? 'Sin plataforma';
              String jugadorDestacado =
                  juegoMap['jugadorDestacado'] ?? 'Sin jugador';
              String imagenUrl = juegoMap['imagenUrl'] ?? '';

              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/detalles',
                    arguments: juegoMap,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: (imagenUrl.isNotEmpty)
                              ? Image.network(
                                  imagenUrl,
                                  height: 80,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 80,
                                      color: Colors.grey[800],
                                      child: const Icon(
                                        Icons.broken_image,
                                        color: Colors.white54,
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  height: 80,
                                  color: Colors.grey[800],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white54,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          juego,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Género: $genero",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          "Plataforma: $plataforma",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),

                        const Spacer(), // Empuja el contenido hacia arriba y los botones hacia abajo
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.yellow.shade700,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                onPressed: () {
                                  mostrarDialogoAgregar(
                                    context,
                                    id: juegoId,
                                    juegoExistente: juegoMap,
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                tooltip: 'Editar',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                onPressed: () {
                                  firestoreService.eliminarJuego(juegoId);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                tooltip: 'Eliminar',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarDialogoAgregar(context),
        backgroundColor: const Color(0xFF00C8FF),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void mostrarDialogoAgregar(
    BuildContext context, {
    String? id,
    Map<String, dynamic>? juegoExistente,
  }) {
    if (juegoExistente != null) {
      juegoCrtl.text = juegoExistente['juegos'] ?? '';
      generoCrtl.text = juegoExistente['genero'] ?? '';
      plataformaCrtl.text = juegoExistente['plataforma'] ?? '';
      jugadorDestacadoCrtl.text = juegoExistente['jugadorDestacado'] ?? '';
      imagenUrlCrtl.text = juegoExistente['imagenUrl'] ?? '';
    } else {
      juegoCrtl.clear();
      generoCrtl.clear();
      plataformaCrtl.clear();
      jugadorDestacadoCrtl.clear();
      imagenUrlCrtl.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF212121),
          title: Text(
            id == null ? 'Agregar juego' : 'Actualizar juego',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: juegoCrtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Nombre del juego',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
                TextField(
                  controller: generoCrtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Género',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
                TextField(
                  controller: plataformaCrtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Plataforma',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
                TextField(
                  controller: jugadorDestacadoCrtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Jugador destacado',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
                TextField(
                  controller: imagenUrlCrtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'URL de la imagen',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Color(0xFF00C8FF)),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final juego = juegoCrtl.text.trim();
                final genero = generoCrtl.text.trim();
                final plataforma = plataformaCrtl.text.trim();
                final jugador = jugadorDestacadoCrtl.text.trim();
                final imagenUrl = imagenUrlCrtl.text.trim();

                if (juego.isEmpty ||
                    genero.isEmpty ||
                    plataforma.isEmpty ||
                    jugador.isEmpty) {
                  return;
                }

                if (id == null) {
                  firestoreService.agregarJuego(
                    juego,
                    genero,
                    plataforma,
                    jugador,
                    imagenUrl,
                  );
                } else {
                  firestoreService.actualizarJuego(
                    id,
                    juego,
                    genero,
                    plataforma,
                    jugador,
                    imagenUrl,
                  );
                }

                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: Text(id == null ? 'Agregar' : 'Actualizar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C8FF),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }
}
