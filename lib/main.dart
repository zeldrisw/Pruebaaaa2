import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import 'firebase_options.dart';

const _medicalServicesUrl = 'https://jritsqmet.github.io/web-api/medico.json';
const _primaryColor = Color(0xFF087E8B);
const _specialties = [
  'Medicina general',
  'Pediatría',
  'Odontología',
  'Cardiología',
  'Dermatología',
  'Nutrición',
  'Psicología',
  'Fisioterapia',
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseConfigured = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseConfigured = true;
  } on FirebaseException catch (error) {
    debugPrint('Firebase initialization failed: ${error.message}');
  }
  runApp(MyApp(firebaseConfigured: firebaseConfigured));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.firebaseConfigured = false});

  final bool firebaseConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediTurnos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _primaryColor),
        scaffoldBackgroundColor: const Color(0xFFF5F8FA),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE3EAEE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _primaryColor, width: 1.5),
          ),
        ),
      ),
      home: WelcomeScreen(firebaseConfigured: firebaseConfigured),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDF4F2),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: const Icon(
                      Icons.medical_services_outlined,
                      color: _primaryColor,
                      size: 56,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Tu salud, más cerca',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF17323A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Encuentra servicios médicos y agenda tu próxima cita '
                    'de forma sencilla.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: const Color(0xFF60777D), height: 1.5),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('welcome-login'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LoginScreen(
                            firebaseConfigured: firebaseConfigured,
                          ),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Iniciar sesión'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('welcome-register'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RegistrationScreen(
                            firebaseConfigured: firebaseConfigured,
                          ),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Crear una cuenta'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Desarrollado por Nicolas  ·  GitHub: @zeldrisw',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF60777D), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  Widget build(BuildContext context) => _AuthenticationScreen(
    firebaseConfigured: firebaseConfigured,
    isRegistration: false,
  );
}

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  Widget build(BuildContext context) => _AuthenticationScreen(
    firebaseConfigured: firebaseConfigured,
    isRegistration: true,
  );
}

class _AuthenticationScreen extends StatefulWidget {
  const _AuthenticationScreen({
    required this.firebaseConfigured,
    required this.isRegistration,
  });

  final bool firebaseConfigured;
  final bool isRegistration;

  @override
  State<_AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<_AuthenticationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!widget.firebaseConfigured) {
      await _showAlert(
        context,
        'Firebase no configurado',
        'Conecta tu proyecto Firebase siguiendo los pasos del README para '
            'habilitar el acceso.',
      );
      return;
    }

    setState(() => _isBusy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (widget.isRegistration) {
        await auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) =>
              ServicesScreen(firebaseConfigured: widget.firebaseConfigured),
        ),
        (_) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      await _showAlert(
        context,
        'No se pudo ${widget.isRegistration ? 'crear la cuenta' : 'iniciar sesión'}',
        _authenticationErrorMessage(error.code),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await _showAlert(
        context,
        'Error de Firebase',
        error.message ?? error.code,
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRegistration = widget.isRegistration;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    isRegistration ? Icons.person_add_alt_1 : Icons.lock_open,
                    color: _primaryColor,
                    size: 48,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isRegistration ? 'Crear cuenta' : 'Bienvenido de nuevo',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRegistration
                        ? 'Regístrate con tu correo y una contraseña segura.'
                        : 'Inicia sesión para consultar y reservar servicios.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF60777D)),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty || !email.contains('@')) {
                        return 'Ingresa un correo válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    autofillHints: [
                      isRegistration
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) {
                      if ((value ?? '').length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isBusy ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: _isBusy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isRegistration ? 'Registrarme' : 'Ingresar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _authenticationErrorMessage(String code) => switch (code) {
  'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
  'invalid-email' => 'El correo electrónico no es válido.',
  'weak-password' => 'La contraseña es demasiado débil.',
  'user-not-found' ||
  'wrong-password' ||
  'invalid-credential' => 'El correo o la contraseña son incorrectos.',
  'too-many-requests' => 'Demasiados intentos. Inténtalo más tarde.',
  'network-request-failed' => 'No hay conexión. Comprueba tu internet.',
  _ => 'Ocurrió un error de autenticación. Inténtalo de nuevo.',
};

Future<void> _showAlert(
  BuildContext context,
  String title,
  String message,
) async {
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

class MedicalService {
  const MedicalService({
    required this.name,
    required this.provider,
    required this.location,
    required this.description,
    required this.schedule,
    required this.phone,
    required this.email,
    required this.imageUrl,
    required this.price,
    required this.duration,
  });

  final String name;
  final String provider;
  final String location;
  final String description;
  final String schedule;
  final String phone;
  final String email;
  final String imageUrl;
  final String price;
  final String duration;

  factory MedicalService.fromJson(Map<String, dynamic> json) {
    final provider = json['proveedor'] as Map<String, dynamic>;
    final location = provider['ubicacion'] as Map<String, dynamic>;
    final contact = json['contacto'] as Map<String, dynamic>;
    final info = json['info'] as Map<String, dynamic>;
    return MedicalService(
      name: json['nombre'] as String,
      provider: provider['nombre'] as String,
      location: '${location['direccion']}, ${location['ciudad']}',
      description: json['descripcion'] as String,
      schedule: json['horario'] as String,
      phone: contact['telefono'] as String,
      email: contact['email'] as String,
      imageUrl: info['imagen'] as String,
      price: info['precio'] as String,
      duration: info['duracion'] as String,
    );
  }

  static Future<List<MedicalService>> fetchAll() async {
    final response = await http.get(Uri.parse(_medicalServicesUrl));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'La API respondió con estado ${response.statusCode}.',
        Uri.parse(_medicalServicesUrl),
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final services = data['servicio_medico'] as List<dynamic>;
    return services
        .map(
          (service) => MedicalService.fromJson(service as Map<String, dynamic>),
        )
        .toList();
  }
}

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late Future<List<MedicalService>> _services;

  @override
  void initState() {
    super.initState();
    _services = MedicalService.fetchAll();
  }

  void _retry() {
    setState(() => _services = MedicalService.fetchAll());
  }

  Future<void> _showServiceDetails(MedicalService service) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(service.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(service.description),
              const SizedBox(height: 14),
              _DetailLine(label: 'Proveedor', value: service.provider),
              _DetailLine(label: 'Ubicación', value: service.location),
              _DetailLine(label: 'Horario', value: service.schedule),
              _DetailLine(label: 'Precio', value: service.price),
              _DetailLine(label: 'Duración', value: service.duration),
              _DetailLine(label: 'Teléfono', value: service.phone),
              _DetailLine(label: 'Correo', value: service.email),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servicios médicos')),
      drawer: _AppDrawer(
        firebaseConfigured: widget.firebaseConfigured,
        currentPage: 'Servicios',
      ),
      body: FutureBuilder<List<MedicalService>>(
        future: _services,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LoadError(onRetry: _retry);
          }
          final services = snapshot.data ?? const <MedicalService>[];
          if (services.isEmpty) {
            return const Center(child: Text('No hay servicios disponibles.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 1,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      service.imageUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 72,
                        height: 72,
                        color: const Color(0xFFDDF4F2),
                        child: const Icon(
                          Icons.medical_services_outlined,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    service.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      service.schedule,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showServiceDetails(service),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text.rich(
        TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: _primaryColor,
            ),
            const SizedBox(height: 12),
            const Text(
              'No se pudieron cargar los servicios médicos.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  String? _specialty;
  DateTime? _appointmentDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _appointmentDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: 'Selecciona el día de la cita',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
    );
    if (selected != null) setState(() => _appointmentDate = selected);
  }

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_appointmentDate == null) {
      await _showAlert(
        context,
        'Falta el día',
        'Selecciona el día de la cita.',
      );
      return;
    }
    if (!widget.firebaseConfigured) {
      await _showAlert(
        context,
        'Firebase no configurado',
        'Conecta tu proyecto Firebase siguiendo los pasos del README para '
            'guardar citas.',
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await _showAlert(
        context,
        'Sesión requerida',
        'Inicia sesión para poder guardar una cita.',
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final appointmentId = _idController.text.trim();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('appointments')
          .doc(appointmentId)
          .set({
            'id': appointmentId,
            'specialty': _specialty,
            'day': _appointmentDate!.toIso8601String().split('T').first,
            'createdAt': FieldValue.serverTimestamp(),
          });
      if (!mounted) return;
      _idController.clear();
      setState(() {
        _specialty = null;
        _appointmentDate = null;
      });
      await _showAlert(
        context,
        'Cita guardada',
        'La cita se guardó correctamente.',
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await _showAlert(
        context,
        'No se pudo guardar la cita',
        error.message ?? error.code,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agendar cita')),
      drawer: _AppDrawer(
        firebaseConfigured: widget.firebaseConfigured,
        currentPage: 'Citas',
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Nueva cita médica',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _idController,
                        decoration: const InputDecoration(
                          labelText: 'ID de la cita',
                          prefixIcon: Icon(Icons.tag),
                        ),
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Ingresa el ID de la cita'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _specialty,
                        decoration: const InputDecoration(
                          labelText: 'Especialidad',
                          prefixIcon: Icon(Icons.health_and_safety_outlined),
                        ),
                        items: _specialties
                            .map(
                              (specialty) => DropdownMenuItem(
                                value: specialty,
                                child: Text(specialty),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _specialty = value),
                        validator: (value) => value == null
                            ? 'Selecciona una especialidad'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(
                          _appointmentDate == null
                              ? 'Seleccionar día'
                              : 'Día: ${_formatDate(_appointmentDate!)}',
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _saveAppointment,
                        icon: _isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Guardar cita'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.firebaseConfigured,
    required this.currentPage,
  });

  final bool firebaseConfigured;
  final String currentPage;

  Future<void> _openPage(BuildContext context, String page) async {
    Navigator.of(context).pop();
    if (page == currentPage) return;
    final screen = page == 'Citas'
        ? AppointmentsScreen(firebaseConfigured: firebaseConfigured)
        : ServicesScreen(firebaseConfigured: firebaseConfigured);
    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _signOut(BuildContext context) async {
    Navigator.of(context).pop();
    if (!firebaseConfigured) {
      await _showAlert(
        context,
        'Firebase no configurado',
        'Conecta tu proyecto Firebase para cerrar la sesión.',
      );
      return;
    }
    try {
      await FirebaseAuth.instance.signOut();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => WelcomeScreen(firebaseConfigured: firebaseConfigured),
        ),
        (_) => false,
      );
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      await _showAlert(
        context,
        'No se pudo cerrar sesión',
        error.message ?? error.code,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = firebaseConfigured
        ? FirebaseAuth.instance.currentUser?.email
        : null;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: _primaryColor),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person_outline, color: _primaryColor),
              ),
              accountName: const Text('MediTurnos'),
              accountEmail: Text(email ?? 'Servicios médicos y citas'),
            ),
            ListTile(
              leading: const Icon(Icons.medical_services_outlined),
              title: const Text('Servicios'),
              selected: currentPage == 'Servicios',
              onTap: () => _openPage(context, 'Servicios'),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Citas'),
              selected: currentPage == 'Citas',
              onTap: () => _openPage(context, 'Citas'),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              onTap: () => _signOut(context),
            ),
          ],
        ),
      ),
    );
  }
}
