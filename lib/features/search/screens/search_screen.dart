import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/storage/local_storage_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController();
  List<dynamic> _resultados = [];
  bool _busquedaRealizada = false;
  bool _modoCamara = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _realizarBusqueda(String query) async {
    if (query.trim().isEmpty) return;
    final resultados = await LocalStorageService.instance.buscarProductos(query);
    setState(() {
      _resultados = resultados;
      _busquedaRealizada = true;
    });
  }

  void _onDetectarCodigo(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        final String codigo = barcode.rawValue!;
        _searchCtrl.text = codigo;
        setState(() => _modoCamara = false); // Cambiar a vista de resultados
        _realizarBusqueda(codigo);
        break;
      }
    }
  }

  void _decrementarStock(String id, int existenciaActual) async {
    if (existenciaActual <= 0) return;
    await LocalStorageService.instance.decrementarStock(id, existenciaActual);
    _realizarBusqueda(_searchCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Búsqueda por Escaneo', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 45,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _modoCamara = true),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _modoCamara ? Theme.of(context).primaryColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text('Cámara', style: TextStyle(color: _modoCamara ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _modoCamara = false),
                      child: Container(
                        decoration: BoxDecoration(
                          color: !_modoCamara ? Theme.of(context).primaryColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text('Manual', style: TextStyle(color: !_modoCamara ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (_modoCamara)
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      MobileScanner(
                        controller: _scannerController,
                        onDetect: _onDetectarCodigo,
                      ),
                      Container(
                        width: 200,
                        height: 100,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.redAccent, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              TextField(
                controller: _searchCtrl,
                onSubmitted: _realizarBusqueda,
                decoration: InputDecoration(
                  hintText: 'Ej. Código o nombre de producto...',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {
                        _resultados = [];
                        _busquedaRealizada = false;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Coincidencia Encontrada', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_resultados.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {
                        _resultados = [];
                        _busquedaRealizada = false;
                      });
                    }, 
                    child: const Text('Escanear de Nuevo', style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                  )
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: _resultados.isEmpty
                  ? Center(child: Text(_busquedaRealizada ? 'Sin resultados' : '', style: const TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: _resultados.length,
                      itemBuilder: (context, index) {
                        final item = _resultados[index];
                        final int stock = item['existencia'] ?? 0;

                        return Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 55, height: 55, color: Colors.grey[800],
                                      child: const Icon(Icons.music_note, color: Colors.white54),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['nombre'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                                        Text('${item['marca'] ?? ''} • ${item['categoria'] ?? ''}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.0),
                                child: Divider(color: Colors.white12, height: 1),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Precio Venta', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                      Text('\$${item['precio_venta'] ?? 0}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          const Text('Disponibilidad', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                          Row(
                                            children: [
                                              Icon(Icons.circle, color: stock > 0 ? Colors.greenAccent : Colors.redAccent, size: 8),
                                              const SizedBox(width: 4),
                                              Text('$stock u.', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        onPressed: stock > 0 ? () => _decrementarStock(item['id'].toString(), stock) : null,
                                        icon: const Icon(Icons.remove_shopping_cart_outlined, size: 20),
                                        style: IconButton.styleFrom(
                                          backgroundColor: Colors.redAccent.withOpacity(0.2),
                                          foregroundColor: Colors.redAccent,
                                        ),
                                        tooltip: 'Vender / Restar 1',
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}