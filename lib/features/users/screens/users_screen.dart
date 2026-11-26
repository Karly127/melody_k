import 'package:flutter/material.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../auth/screens/login_screen.dart';

class UsersScreen extends StatefulWidget {
  final bool esAdmin;
  final Map<String, dynamic> usuarioActual;
  final Function(Map<String, dynamic>) onUsuarioEditado;

  const UsersScreen({
    super.key, 
    required this.esAdmin, 
    required this.usuarioActual,
    required this.onUsuarioEditado
  });

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<dynamic> _usuarios = [];

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    final datos = await LocalStorageService.instance.obtenerUsuarios();
    setState(() => _usuarios = datos);
  }

  // Widget reutilizable para renderizar el avatar con foto URL o icono fallback
  Widget _buildAvatar(String? fotoUrl, {double radius = 24}) {
    final bool tieneFoto = fotoUrl != null && fotoUrl.trim().isNotEmpty;
    
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.redAccent,
      backgroundImage: tieneFoto ? NetworkImage(fotoUrl) : null,
      child: !tieneFoto
          ? Icon(Icons.person, size: radius * 1.2, color: Colors.white)
          : null,
    );
  }

  void _abrirFormularioUsuario([dynamic usuario]) {
    final nombreCtrl = TextEditingController(text: usuario?['nombre'] ?? '');
    final usuarioCtrl = TextEditingController(text: usuario?['usuario'] ?? '');
    final passwordCtrl = TextEditingController(text: usuario?['password'] ?? '');
    final fotoUrlCtrl = TextEditingController(text: usuario?['foto_url'] ?? '');
    bool esAdminCheck = (usuario?['es_admin'] ?? 0) == 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF222222),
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
                Text(
                  usuario == null ? 'Nuevo Usuario' : 'Editar Usuario', 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre completo', filled: true)),
                const SizedBox(height: 12),
                TextField(controller: usuarioCtrl, decoration: const InputDecoration(labelText: 'Nombre de usuario', filled: true)),
                const SizedBox(height: 12),
                TextField(controller: passwordCtrl, decoration: const InputDecoration(labelText: 'Contraseña', filled: true), obscureText: true),
                const SizedBox(height: 12),
                // Campo para la URL de la foto de perfil
                TextField(
                  controller: fotoUrlCtrl, 
                  decoration: const InputDecoration(
                    labelText: 'URL de Foto de Perfil (Opcional)', 
                    filled: true,
                    prefixIcon: Icon(Icons.link, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('¿Es Administrador?'),
                  value: esAdminCheck,
                  onChanged: (val) => setModalState(() => esAdminCheck = val),
                ),
                const SizedBox(height: 20),
                
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () async {
                          final Map<String, dynamic> datosUser = {
                            'nombre': nombreCtrl.text,
                            'usuario': usuarioCtrl.text,
                            'password': passwordCtrl.text,
                            'foto_url': fotoUrlCtrl.text.trim(),
                            'es_admin': esAdminCheck ? 1 : 0,
                          };

                          if (usuario == null) {
                            await LocalStorageService.instance.insertarUsuario(datosUser);
                          } else {
                            await LocalStorageService.instance.actualizarUsuario(usuario['id'].toString(), datosUser);
                            if (widget.usuarioActual['id'] == usuario['id']) {
                              widget.onUsuarioEditado({...datosUser, 'id': usuario['id']});
                            }
                          }

                          if (!mounted) return;
                          Navigator.pop(ctx);
                          _cargarUsuarios();
                        },
                        child: Text(usuario == null ? 'Guardar' : 'Actualizar', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    
                    if (usuario != null && widget.esAdmin) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () async {
                          await LocalStorageService.instance.eliminarUsuario(usuario['id'].toString());
                          if (!mounted) return;
                          Navigator.pop(ctx);
                          _cargarUsuarios();
                        },
                        child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ],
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
        title: const Text('Cuenta', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
          )
        ],
      ),
      floatingActionButton: widget.esAdmin ? FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: () => _abrirFormularioUsuario(),
        child: const Icon(Icons.add, color: Colors.white),
      ) : null,
      body: Column(
        children: [
          // Tarjeta de perfil del usuario logueado con foto dinámica
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _buildAvatar(widget.usuarioActual['foto_url'], radius: 30),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.usuarioActual['nombre'] ?? 'Usuario', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(widget.esAdmin ? 'Administrador' : 'Empleado', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Align(alignment: Alignment.centerLeft, child: Text('Todos los usuarios', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white))),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _usuarios.length,
              itemBuilder: (context, index) {
                final u = _usuarios[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151515),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: ListTile(
                    leading: _buildAvatar(u['foto_url'], radius: 20),
                    title: Text(u['nombre'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    subtitle: Text('@${u['usuario'] ?? ''}', style: const TextStyle(color: Colors.grey)),
                    trailing: widget.esAdmin ? IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white54),
                      onPressed: () => _abrirFormularioUsuario(u),
                    ) : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}