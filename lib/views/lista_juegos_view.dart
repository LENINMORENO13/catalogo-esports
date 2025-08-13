import 'package:catalogo_esports_app/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ListaJuegosView extends StatefulWidget {
  const ListaJuegosView({super.key});

  @override
  State<ListaJuegosView> createState() => _ListaJuegosViewState();
}

final List<String> plataformas = [
  'PC',
  'PlayStation',
  'Xbox',
  'Nintendo Switch',
  'Mobile',
];

final List<String> generos = [
  'Acción',
  'Aventura',
  'Deportes',
  'Estrategia',
  'RPG',
  'Simulación',
];

final List<String> imagenesEjemplo = [
  'assets/images/VALORANT.jpg',
  'assets/images/APEX.jpg',
  'assets/images/FIFA25.jpg',
  'assets/images/FORNITE.jpg',
  'assets/images/COD-WARZONE.jpg',
  'assets/images/NBA2K.jpg',
  'assets/images/LOL.jpg',
  'assets/images/TEKKEN8.jpg',
  'assets/images/ROCKET-LEAGUE.jpg',
  'assets/images/COUNTER-STRIKER.jpg',
  'assets/images/DOTA2.jpg',
  'assets/images/STREET-FIGHTER.jpg',
  'assets/images/OVERWATCH2.jpg',
];

class _ListaJuegosViewState extends State<ListaJuegosView> {
  String? plataformaSeleccionada;
  String? generoSeleccionado;
  final FirestoreService firestoreService = FirestoreService();
  final TextEditingController juegoCrtl = TextEditingController();
  final TextEditingController jugadorDestacadoCrtl = TextEditingController();
  final TextEditingController imagenUrlCrtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D1F23),  // Fondo oscuro gamer
      appBar: AppBar(
        title: const Text(
          'Catálogo eSports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'RussoOne',  // Tipografía gamer
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: const Color(0xFF2C2F36),  // Fondo oscuro
        foregroundColor: Colors.white,
        centerTitle: true,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF00C8FF), width: 3.0),  // Línea inferior azul neón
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
              childAspectRatio: 0.75, // Ajuste final para resolver el desbordamiento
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
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2A2E36), // Color base oscuro
                        Color(0xFF1A1F26), // Sombra más profunda
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.6), // Sombra más fuerte
                        spreadRadius: 2,
                        blurRadius: 12,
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
                              ? Image.asset(
                                  imagenUrl,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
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
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Género: $genero",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          "Plataforma: $plataforma",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.shade600,
                                    Colors.blue.shade400,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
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
      generoSeleccionado = juegoExistente['genero'] ?? '';
      plataformaSeleccionada = juegoExistente['plataforma'] ?? '';
      jugadorDestacadoCrtl.text = juegoExistente['jugadorDestacado'] ?? '';
      imagenUrlCrtl.text = juegoExistente['imagenUrl'] ?? '';
    } else {
      juegoCrtl.clear();
      generoSeleccionado = null;
      plataformaSeleccionada = null;
      jugadorDestacadoCrtl.clear();
      imagenUrlCrtl.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF212121), // Fondo oscuro
          title: Text(
            id == null ? 'Agregar juego' : 'Actualizar juego',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: juegoCrtl,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Nombre del juego',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Género
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Género',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: const Color(0xFF2C2C2C),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  value: generoSeleccionado,
                  items: generos.map((genero) {
                    return DropdownMenuItem(value: genero, child: Text(genero));
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      generoSeleccionado = valor;
                    });
                  },
                ),
                const SizedBox(height: 12),
                // Plataforma
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Plataforma',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: const Color(0xFF2C2C2C),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  value: plataformaSeleccionada,
                  items: plataformas.map((plataforma) {
                    return DropdownMenuItem(
                      value: plataforma,
                      child: Text(plataforma),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      plataformaSeleccionada = valor;
                    });
                  },
                ),
                const SizedBox(height: 12),
                // Jugador destacado
                TextField(
                  controller: jugadorDestacadoCrtl,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Jugador destacado',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Imagen
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Imagen',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: const Color(0xFF2C2C2C),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  value: imagenUrlCrtl.text.isNotEmpty
                      ? imagenUrlCrtl.text
                      : null,
                  items: imagenesEjemplo.map((imgPath) {
                    final nombre = imgPath.split('/').last;
                    return DropdownMenuItem(
                      value: imgPath,
                      child: Text(nombre),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      imagenUrlCrtl.text = valor ?? '';
                    });
                  },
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
                final genero = generoSeleccionado ?? '';
                final plataforma = plataformaSeleccionada ?? '';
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
