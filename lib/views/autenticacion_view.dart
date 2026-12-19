import 'package:flutter/material.dart';
import '../routes/rutas.dart';

class AutenticacionView extends StatefulWidget {
  final bool registro;
  const AutenticacionView({super.key, this.registro = false});
  @override
  State<AutenticacionView> createState() => _AutenticacionViewState();
}

class _AutenticacionViewState extends State<AutenticacionView> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _ocultar = true;
  @override
  void dispose() { _nombre.dispose(); _correo.dispose(); _clave.dispose(); super.dispose(); }

  void _continuar() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.registro ? 'Registro de demostración exitoso' : 'Inicio de sesión exitoso')));
    Navigator.pushNamedAndRemoveUntil(context, Rutas.catalogo, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final registro = widget.registro;
    return Scaffold(
      appBar: AppBar(title: Text(registro ? 'Crear cuenta' : 'Iniciar sesión')),
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.movie_filter, size: 76), const SizedBox(height: 12),
          Text(registro ? 'Únete a QuitoFlix' : 'Qué gusto verte de nuevo', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 28),
          if (registro) ...[
            TextFormField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu nombre' : null),
            const SizedBox(height: 16),
          ],
          TextFormField(controller: _correo, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Correo electrónico', prefixIcon: Icon(Icons.email), border: OutlineInputBorder()), validator: (v) => v == null || !v.contains('@') || !v.contains('.') ? 'Ingresa un correo válido' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _clave, obscureText: _ocultar, decoration: InputDecoration(labelText: 'Contraseña', prefixIcon: const Icon(Icons.lock), border: const OutlineInputBorder(), suffixIcon: IconButton(icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _ocultar = !_ocultar))), validator: (v) => v == null || v.length < 6 ? 'Mínimo 6 caracteres' : null),
          const SizedBox(height: 24), FilledButton(onPressed: _continuar, child: Text(registro ? 'Registrarme' : 'Entrar')),
          TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AutenticacionView(registro: !registro))), child: Text(registro ? '¿Ya tienes cuenta? Inicia sesión' : '¿No tienes cuenta? Regístrate')),
        ]))))),
    );
  }
}
