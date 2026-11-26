import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/storage/local_storage_service.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<dynamic> _productos = [];
  List<String> _categorias = [];
  List<String> _marcas = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final productos = await LocalStorageService.instance.obtenerProductos();
    final categorias = await LocalStorageService.instance.obtenerCategorias();
    final marcas = await LocalStorageService.instance.obtenerMarcas();
    setState(() {
      _productos = productos;
      _categorias = categorias;
      _marcas = marcas;
    });
  }

  InputDecoration _inputEstilo(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF222222),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), 
        borderSide: BorderSide.none,
      ),
    );
  }

  void _abrirFormularioProducto() {
    final codigoCtrl = TextEditingController();
    final nombreCtrl = TextEditingController();
    final marcaCtrl = TextEditingController();
    final precioCompraCtrl = TextEditingController();
    final precioVentaCtrl = TextEditingController();
    final existenciaCtrl = TextEditingController();
    final descripcionCtrl = TextEditingController();
    final fotoUrlCtrl = TextEditingController();
    String? categoriaSeleccionada = _categorias.isNotEmpty ? _categorias.first : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181818),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            top: 24, 
            left: 24, 
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Registrar Producto', 
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                
                TextField(
                  controller: fotoUrlCtrl,
                  decoration: _inputEstilo('URL de Imagen del Producto (Opcional)').copyWith(
                    prefixIcon: const Icon(Icons.link, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),
                
                TextField(
                  controller: codigoCtrl, 
                  decoration: _inputEstilo('Código de Barras').copyWith(
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: Colors.redAccent),
                      tooltip: 'Escanear con Cámara',
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (scannerCtx) => SizedBox(
                            height: 300,
                            child: MobileScanner(
                              onDetect: (capture) {
                                final List<Barcode> barcodes = capture.barcodes;
                                for (final barcode in barcodes) {
                                  if (barcode.rawValue != null) {
                                    codigoCtrl.text = barcode.rawValue!;
                                    Navigator.pop(scannerCtx);
                                    break;
                                  }
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(controller: nombreCtrl, decoration: _inputEstilo('Nombre de Producto')),
                const SizedBox(height: 12),
                
                // Campo Marca con Autocompletado de Marcas Existentes
                RawAutocomplete<String>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return const Iterable<String>.empty();
                    }
                    return _marcas.where((String option) {
                      return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                    });
                  },
                  onSelected: (String selection) {
                    marcaCtrl.text = selection;
                  },
                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                    // Sincronizar controladores
                    controller.addListener(() {
                      marcaCtrl.text = controller.text;
                    });
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: _inputEstilo('Marca'),
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        color: const Color(0xFF222222),
                        elevation: 4.0,
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 48,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final String option = options.elementAt(index);
                              return ListTile(
                                title: Text(option, style: const TextStyle(color: Colors.white)),
                                onTap: () => onSelected(option),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                
                DropdownButtonFormField<String>(
                  value: categoriaSeleccionada,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF222222),
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputEstilo('Categoría'),
                  items: _categorias.map((String cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (String? nuevoValor) {
                    setModalState(() {
                      categoriaSeleccionada = nuevoValor;
                    });
                  },
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: precioCompraCtrl, 
                        keyboardType: TextInputType.number, 
                        decoration: _inputEstilo('Precio Compra (\$)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: precioVentaCtrl, 
                        keyboardType: TextInputType.number, 
                        decoration: _inputEstilo('Precio Venta (\$)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                TextField(
                  controller: existenciaCtrl, 
                  keyboardType: TextInputType.number, 
                  decoration: _inputEstilo('Cant. Existente'),
                ),
                const SizedBox(height: 12),
                TextField(controller: descripcionCtrl, maxLines: 2, decoration: _inputEstilo('Descripción')),
                const SizedBox(height: 20),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    await LocalStorageService.instance.insertarProducto({
                      'codigo_barras': codigoCtrl.text,
                      'nombre': nombreCtrl.text,
                      'marca': marcaCtrl.text,
                      'categoria': categoriaSeleccionada ?? 'General',
                      'precio_compra': double.tryParse(precioCompraCtrl.text) ?? 0.0,
                      'precio_venta': double.tryParse(precioVentaCtrl.text) ?? 0.0,
                      'existencia': int.tryParse(existenciaCtrl.text) ?? 0,
                      'descripcion': descripcionCtrl.text,
                      'imagen_url': fotoUrlCtrl.text.trim(),
                    });

                    if (!mounted) return;
                    Navigator.pop(ctx);
                    _cargarDatos();
                  },
                  child: const Text(
                    'Guardar Producto', 
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Productos', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: _abrirFormularioProducto,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: _productos.isEmpty
          ? const Center(child: Text('No hay productos en inventario', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _productos.length,
              itemBuilder: (context, index) {
                final p = _productos[index];
                final String? urlFoto = p['imagen_url'];
                final bool tieneFoto = urlFoto != null && urlFoto.trim().isNotEmpty;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(
                          producto: Map<String, dynamic>.from(p),
                          onUpdate: _cargarDatos, 
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 50,
                            height: 50,
                            color: const Color(0xFF222222),
                            child: tieneFoto
                                ? Image.network(urlFoto, fit: BoxFit.cover)
                                : const Icon(Icons.music_note, color: Colors.redAccent, size: 30),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p['nombre'] ?? '', 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${p['marca'] ?? ''} • ${p['categoria'] ?? ''}', 
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              Text(
                                'Código: ${p['codigo_barras'] ?? ''}', 
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${p['precio_venta'] ?? 0}', 
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Stock: ${p['existencia'] ?? 0}', 
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}