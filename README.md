# MediTurnos

Aplicación Flutter para consultar servicios médicos y registrar citas. Incluye
registro e inicio de sesión con Firebase Authentication, y guarda cada cita en
Cloud Firestore bajo la cuenta del usuario que la creó.

## API de servicios

La pantalla **Servicios** consume la API **Consultas Médicas** de Categoría 2:

`https://jritsqmet.github.io/web-api/medico.json`

La lista presenta nombre, horario e imagen. Al tocar un servicio se muestran
sus datos de proveedor, ubicación, descripción, precio, duración y contacto.

## Configuración de Firebase

El repositorio no incluye las credenciales de un proyecto Firebase. Para
habilitar el registro, el inicio de sesión y el guardado de citas:

1. Crea o selecciona un proyecto en [Firebase Console](https://console.firebase.google.com/).
2. Habilita **Authentication > Sign-in method > Email/Password**.
3. Crea una base de datos en **Firestore Database**.
4. Instala FlutterFire CLI si aún no está disponible:

   ```sh
   dart pub global activate flutterfire_cli
   ```

5. Desde la raíz del proyecto, configura las plataformas móviles:

   ```sh
   flutterfire configure
   ```

   Selecciona el proyecto y las plataformas que usarás. El comando genera
   `lib/firebase_options.dart`, que reemplaza el archivo de configuración
   pendiente incluido en este proyecto. Ese archivo contiene identificadores
   públicos de Firebase, no credenciales privadas; conserva la configuración
   generada para que la app pueda inicializar Firebase.
6. Publica las reglas de seguridad incluidas en `firestore.rules` en **Firestore
   Database > Rules**.
7. Ejecuta:

   ```sh
   flutter pub get
   flutter run
   ```

Las citas se guardan en `users/{uid}/appointments/{id}` con el ID, especialidad,
día y fecha de creación. Configura reglas de Firestore para que cada usuario
solo pueda leer y escribir en sus propias citas.

Si Firebase todavía no está configurado, la app muestra la pantalla de bienvenida
y los servicios disponibles, pero autenticación y guardado de citas informan
que falta la configuración.

## Validación

```sh
flutter analyze
flutter test
```
