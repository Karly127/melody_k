import 'package:cloud_firestore/cloud_firestore.dart';

typedef MapData = Map<String, dynamic>;

class LocalStorageService {
  static final LocalStorageService instance = LocalStorageService._init();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  LocalStorageService._init();

  // --- MÓDULO DE MARCAS ---
  Future<List<String>> obtenerMarcas() async {
    final query = await _db.collection('productos').get();
    final Set<String> marcasSet = {};
    
    for (var doc in query.docs) {
      final marca = (doc.data()['marca'] ?? '').toString().trim();
      if (marca.isNotEmpty) {
        marcasSet.add(marca);
      }
    }
    return marcasSet.toList()..sort();
  }

  // --- MÓDULO DE CATEGORÍAS ---
  Future<List<String>> obtenerCategorias() async {
    final query = await _db.collection('categorias').get();
    if (query.docs.isEmpty) {
      return [
        'Instrumentos de Cuerdas',
        'Percusiones',
        'Teclados',
        'Instrumentos de Viento',
        'Acordeones',
        'Monitores estudio',
        'Audio',
        'Iluminación',
      ];
    }
    return query.docs
        .map((doc) => (doc.data()['nombre'] ?? '').toString())
        .where((nombre) => nombre.isNotEmpty)
        .toList();
  }

  // --- MÓDULO DE USUARIOS ---
  Future<MapData?> validarCredenciales(String usuario, String password) async {
    final query = await _db
        .collection('usuarios')
        .where('usuario', isEqualTo: usuario)
        .where('password', isEqualTo: password)
        .get();

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final MapData data = doc.data();
      data['id'] = doc.id;
      return data;
    }
    return null;
  }

  Future<List<MapData>> obtenerUsuarios() async {
    final query = await _db.collection('usuarios').get();
    final List<MapData> lista = [];
    for (var doc in query.docs) {
      final MapData data = doc.data();
      data['id'] = doc.id;
      lista.add(data);
    }
    return lista;
  }

  Future<void> insertarUsuario(MapData usuario) async {
    await _db.collection('usuarios').add(usuario);
  }

  Future<void> actualizarUsuario(String id, MapData usuario) async {
    await _db.collection('usuarios').doc(id).update(usuario);
  }

  Future<void> eliminarUsuario(String id) async {
    await _db.collection('usuarios').doc(id).delete();
  }

  // --- MÓDULO DE PRODUCTOS ---
  Future<void> insertarProducto(MapData producto) async {
    await _db.collection('productos').add(producto);
  }

  Future<List<MapData>> obtenerProductos() async {
    final query = await _db.collection('productos').orderBy('nombre').get();
    final List<MapData> lista = [];
    for (var doc in query.docs) {
      final MapData data = doc.data();
      data['id'] = doc.id;
      lista.add(data);
    }
    return lista;
  }

  Future<List<MapData>> buscarProductos(String queryText) async {
    final query = await _db.collection('productos').get();
    final String busqueda = queryText.toLowerCase();
    final List<MapData> resultados = [];

    for (var doc in query.docs) {
      final MapData data = doc.data();
      data['id'] = doc.id;
      
      final String nombre = (data['nombre'] ?? '').toString().toLowerCase();
      final String categoria = (data['categoria'] ?? '').toString().toLowerCase();
      final String codigo = (data['codigo_barras'] ?? '').toString().toLowerCase();

      if (nombre.contains(busqueda) || categoria.contains(busqueda) || codigo.contains(busqueda)) {
        resultados.add(data);
      }
    }

    return resultados;
  }

  Future<void> actualizarProducto(String id, MapData producto) async {
    await _db.collection('productos').doc(id).update(producto);
  }

  Future<void> decrementarStock(String id, int existenciaActual) async {
    if (existenciaActual > 0) {
      await _db.collection('productos').doc(id).update({
        'existencia': existenciaActual - 1,
      });
    }
  }

  Future<void> eliminarProducto(String id) async {
    await _db.collection('productos').doc(id).delete();
  }
}