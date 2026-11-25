<div align="center">

# 🍳 Recetario · App móvil

**Un recetario que cocina contigo**

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-app-3DDC84?logo=android&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth-DD2C00?logo=firebase&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Storage-3FCF8E?logo=supabase&logoColor=white)
![Estado](https://img.shields.io/badge/estado-en%20construcci%C3%B3n-orange)

[☕ Backend](https://github.com/Fernando-Castro-Hernandez/recetario-backend) ·
[Qué hará](#-qué-hará) ·
[Cómo se conecta todo](#-cómo-se-conecta-todo) ·
[Puesta en marcha](#-puesta-en-marcha) ·
[Roadmap](#-roadmap)

</div>

---

> 🚧 **En construcción.** Ya funcionan la cuenta (login, registro y recuperación) y la lista de recetas. El [roadmap](#-roadmap) dice qué existe y qué falta.

## 🥘 ¿Qué es?

**Recetario** es una app móvil para guardar tus recetas con foto y cocinar con ayuda de un asistente que responde **con base en tus propias recetas**: *"¿qué hago con pollo y arroz en 20 minutos?"*.

Este repositorio es la **app** (Flutter). La API que consume vive en [`recetario-backend`](https://github.com/Fernando-Castro-Hernandez/recetario-backend).

## ✨ Qué hará

| | Función | Detalle |
|---|---|---|
| 🔐 | **Cuenta segura** | Registro, login, recuperación de contraseña y Google Sign-In con Firebase. |
| 📖 | **Tus recetas** | Crear, ver, editar y borrar recetas con foto. |
| 🔎 | **Buscar y filtrar** | Por nombre y por categoría. |
| 💬 | **Asistente de cocina** | Un chat que responde usando tus recetas y te dice en cuál se basó. |
| 🐱 | **El Chef** | Mascota propia animada con Rive: sigue lo que escribes, se baja el gorro al teclear la contraseña y festeja al entrar. |
| 👤 | **Perfil** | Tu gafete de usuario y preferencias. |

## 🔌 Cómo se conecta todo

```mermaid
flowchart LR
    app["📱 App Flutter"]
    fb["🔐 Firebase Auth"]
    st["🖼️ Supabase Storage"]
    api["☕ API Spring Boot"]
    db[("🐘 PostgreSQL")]

    app -->|"1. inicia sesión"| fb
    fb -->|"2. entrega un token"| app
    app -->|"3. sube la foto"| st
    app -->|"4. HTTP + token"| api
    api -->|"5. guarda y consulta"| db
```

| Pieza | Para qué sirve |
|---|---|
| **Firebase Auth** | Sabe quién eres y le entrega a la app un token que prueba tu sesión. |
| **Supabase Storage** | Guarda la foto de cada receta y devuelve una URL pública. |
| **API Spring Boot** | Recibe las peticiones de la app y es la única que habla con la base de datos. |

## 🧱 Stack

| Capa | Tecnología | Estado |
|---|---|---|
| Framework | Flutter 3.47 · Dart 3.13 | ✅ |
| Plataformas | Android y web | ✅ |
| Autenticación | Firebase Auth (correo y contraseña) | ✅ |
| Autenticación | Google Sign-In | 🔜 planeado |
| Imágenes | Supabase Storage | 🔜 planeado |
| Datos | API REST propia (Spring Boot) con `http` | ✅ |
| Animación | Rive 0.14 con data binding (el Chef, mascota propia) | ✅ |

## 🗂 Estructura

```text
lib/
├── main.dart              → inicia Firebase y decide la primera pantalla
├── config/api_config.dart → dirección del backend según el dispositivo
├── models/recipe.dart     → convierte el JSON de la API en objetos Dart
├── services/
│   ├── auth_service.dart  → único punto que habla con Firebase Auth
│   └── recipe_api.dart    → único punto que habla con la API
├── utils/validators.dart  → reglas del registro (correo y contraseña)
├── screens/               → login, registro y lista de recetas
└── widgets/               → diálogo de recuperar contraseña
```

## 🚀 Puesta en marcha

**Requisitos:** Flutter 3.47 o superior, un dispositivo o emulador Android (o Chrome) y el [backend](https://github.com/Fernando-Castro-Hernandez/recetario-backend) corriendo.

1. Genera la configuración de Firebase (crea `lib/firebase_options.dart`, ignorado por Git):
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<tu-proyecto> --platforms=android,web
   ```
2. Ejecuta la app según dónde corre:

| Dispositivo | Comando |
|---|---|
| Emulador Android | `flutter run` (usa `http://10.0.2.2:8090`) |
| Chrome | `flutter run -d chrome` (usa `http://localhost:8090`) |
| Celular por USB *(recomendado)* | `adb reverse tcp:8090 tcp:8090` y luego `flutter run --dart-define=API_URL=http://localhost:8090` |
| Celular por Wi-Fi | `flutter run --dart-define=API_URL=http://IP-DE-TU-PC:8090` (misma red; abre el puerto 8090 en el firewall) |

> **¿Por qué `adb reverse`?** Hace que el `localhost:8090` del celular apunte al puerto 8090 de tu PC a través del cable USB. No depende de la red Wi-Fi ni del firewall de Windows.

```powershell
flutter test   # pruebas de las reglas de registro
```

## 🗺 Roadmap

- [x] Proyecto inicial con `flutter create` (Android y web)
- [x] Credenciales fuera del repositorio desde el primer día
- [x] Login seguro (OWASP) con el Chef, mascota propia hecha con la Rive CLI
- [x] Registro con correo institucional y reglas de contraseña
- [x] Recuperación de contraseña y cierre de sesión
- [x] Lista de recetas con categoría y vista "Reintentar" si el servidor no responde
- [ ] Identidad visual: nombre, colores, tipografía y logo
- [ ] Crear, editar y borrar recetas con foto
- [ ] Buscador y filtro por categoría
- [ ] Perfil y Google Sign-In
- [ ] Asistente de cocina
- [ ] Más reacciones del Chef dentro de la app (receta guardada, cargando, lista vacía)

## 🎓 Contexto

Proyecto Integrador de la materia **Desarrollo FrontEnd** (TecDeSoftware), por [Fernando Castro Hernández](https://github.com/Fernando-Castro-Hernandez).
