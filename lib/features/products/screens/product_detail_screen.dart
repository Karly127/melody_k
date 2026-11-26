import 'package:flutter/material.dart';
import '../../../core/storage/local_storage_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> producto;
  final VoidCallback onUpdate;

  const ProductDetailScreen({super.key, required this.producto, required this.onUpdate});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Map<String, dynamic> _producto;
  List<String> _categorias = [];
  List<String> _marcas = [];

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final catList = await LocalStorageService.instance.obtenerCategorias();
    final marcaList = await LocalStorageService.instance.obtenerMarcas();
    setState(() {
      _categorias = catList;
      _marcas = marcaList;
    });
  }

  void _eliminarProducto() async {
    await LocalStorageService.instance.eliminarProducto(_producto['id'].toString());
    widget.onUpdate();
    if (mounted) Navigator.pop(context);
  }

  void _abrirFormularioEdicion() {
    final codigoCtrl = TextEditingController(text: _producto['codigo_barras'] ?? '');
    final nombreCtrl = TextEditingController(text: _producto['nombre'] ?? '');
    final marcaCtrl = TextEditingController(text: _producto['marca'] ?? '');
    final precioCompraCtrl = TextEditingController(text: (_producto['precio_compra'] ?? 0).toString());
    final precioVentaCtrl = TextEditingController(text: (_producto['precio_venta'] ?? 0).toString());
    final descripcionCtrl = TextEditingController(text: _producto['descripcion'] ?? '');
    final fotoUrlCtrl = TextEditingController(text: _producto['imagen_url'] ?? '');
    
    int cantidad = _producto['existencia'] ?? 0;
    String? categoriaSeleccionada = _producto['categoria'];

    if (!_categorias.contains(categoriaSeleccionada) && _categorias.isNotEmpty) {
      categoriaSeleccionada = _categorias.first;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181818),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            top: 24, left: 24, right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Editar Producto', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 16),
                
                TextField(
                  controller: fotoUrlCtrl,
                  decoration: _inputEstilo('URL de Imagen del Producto').copyWith(
                    prefixIcon: const Icon(Icons.link, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),
                
                TextField(controller: codigoCtrl, decoration: _inputEstilo('Código de Barras')),
                const SizedBox(height: 12),
                TextField(controller: nombreCtrl, decoration: _inputEstilo('Nombre de Producto')),
                const SizedBox(height: 12),
                
                // Campo Marca con Autocompletado en Edición
                RawAutocomplete<String>(
                  initialValue: TextEditingValue(text: marcaCtrl.text),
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
                  onChanged: (String? val) {
                    setModalState(() => categoriaSeleccionada = val);
                  },
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(child: TextField(controller: precioCompraCtrl, keyboardType: TextInputType.number, decoration: _inputEstilo('Precio Compra (\$)'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: precioVentaCtrl, keyboardType: TextInputType.number, decoration: _inputEstilo('Precio Venta (\$)'))),
                  ],
                ),
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF222222),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Cant. Existente:', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Row(
                        children: [
                          IconButton(
                            onPressed: cantidad > 0 ? () => setModalState(() => cantidad--) : null,
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                          ),
                          Text('$cantidad', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () => setModalState(() => cantidad++),
                            icon: const Icon(Icons.add_circle_outline, color: Colors.greenAccent),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                TextField(controller: descripcionCtrl, maxLines: 2, decoration: _inputEstilo('Descripción')),
                const SizedBox(height: 20),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, padding: const EdgeInsets.symmetric(vertical: 16)),
                  onPressed: () async {
                    final Map<String, dynamic> datosActualizados = {
                      'codigo_barras': codigoCtrl.text,
                      'nombre': nombreCtrl.text,
                      'marca': marcaCtrl.text,
                      'categoria': categoriaSeleccionada ?? 'General',
                      'precio_compra': double.tryParse(precioCompraCtrl.text) ?? 0.0,
                      'precio_venta': double.tryParse(precioVentaCtrl.text) ?? 0.0,
                      'existencia': cantidad,
                      'descripcion': descripcionCtrl.text,
                      'imagen_url': fotoUrlCtrl.text.trim(),
                    };

                    await LocalStorageService.instance.actualizarProducto(_producto['id'].toString(), datosActualizados);
                    
                    if (!mounted) return;
                    setState(() {
                      _producto = {..._producto, ...datosActualizados};
                    });
                    widget.onUpdate();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Actualizar Producto', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputEstilo(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF222222),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
    );
  }

  Widget _buildFilaDetalle(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(valor, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool enExistencia = (_producto['existencia'] ?? 0) > 0;
    final String? fotoUrl = _producto['imagen_url'];
    final bool tieneFoto = fotoUrl != null && fotoUrl.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Producto', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.barcode_reader, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Text('Código: ${_producto['codigo_barras'] ?? ''}', style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 180, height: 180,
                color: const Color(0xFF222222),
                child: tieneFoto
                    ? Image.network(fotoUrl, fit: BoxFit.cover)
                    : const Icon(Icons.music_note, size: 80, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            
            Text(_producto['nombre'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text('${_producto['marca'] ?? ''} • ${_producto['categoria'] ?? ''}', style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: enExistencia ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: enExistencia ? Colors.greenAccent : Colors.redAccent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: enExistencia ? Colors.greenAccent : Colors.redAccent),
                  const SizedBox(width: 8),
                  Text(enExistencia ? 'En Existencia' : 'Agotado', style: TextStyle(color: enExistencia ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _buildFilaDetalle('Marca', _producto['marca'] ?? ''),
                  const Divider(color: Colors.white12),
                  _buildFilaDetalle('Categoría', _producto['categoria'] ?? ''),
                  const Divider(color: Colors.white12),
                  _buildFilaDetalle('Precio Compra', '\$${_producto['precio_compra'] ?? 0}'),
                  const Divider(color: Colors.white12),
                  _buildFilaDetalle('Precio Venta', '\$${_producto['precio_venta'] ?? 0}'),
                  const Divider(color: Colors.white12),
                  _buildFilaDetalle('Cantidad Existente', '${_producto['existencia'] ?? 0} unidades'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _abrirFormularioEdicion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Editar Producto', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: _eliminarProducto,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent, fontSize: 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}