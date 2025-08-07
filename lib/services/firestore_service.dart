import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference juegos = FirebaseFirestore.instance.collection(
    'juegos',
  );

  Future<void> agregarJuego(
    String juego,
    String genero,
    String plataforma,
    String jugadorDestacado,
    String imagenUrl,
  ) {
    if (juego.isEmpty) {
      throw ArgumentError('El nombre del juego no puede estar vacio');
    }
    return juegos.add({
      'juegos': juego,
      'genero': genero,
      'plataforma': plataforma,
      'jugadorDestacado': jugadorDestacado,
      'imagenUrl': imagenUrl,
    });
  }

  Stream<QuerySnapshot> obtenerJuegos() {
    return juegos.orderBy('juegos', descending: true).snapshots();
  }

  Future<void> actualizarJuego(String docId, String nuevojuego, String genero, String plataforma, String jugadorDestacado, String imagenUrl)async{
    await FirebaseFirestore.instance.collection('juegos').doc(docId).update({
      'juegos': nuevojuego,
      'genero': genero,
      'plataforma':plataforma,
      'jugadorDestacado': jugadorDestacado,
      'imagenUrl': imagenUrl,  
    });
  }

  Future<void> eliminarJuego(String id) {
    return juegos.doc(id).delete();
  }
}