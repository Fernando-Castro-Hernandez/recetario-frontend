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

> 🚧 **En construcción.** Ya funcionan la cuenta (login, registro y recuperación) y el CRUD de recetas con buscador y filtro. El [roadmap](#-roadmap) dice qué existe y qué falta.

## 🥘 ¿Qué es?

**Recetario** es una app móvil para guardar tus recetas con foto y cocinar con ayuda de un asistente que responde **con base en tus propias recetas**: *"¿qué hago con pollo y arroz en 20 minutos?"*.

Este repositorio es la **app** (Flutter). La API que consume vive en [`recetario-backend`](https://github.com/Fernando-Castro-Hernandez/recetario-backend).

## ✨ Qué hará

| | Función | Detalle |
|---|---|---|
| 🔐 | **Cuenta segura** | Registro, login, recuperación de contraseña y Google Sign-In con Firebase. |
| 📖 | **Tus recetas** | Catálogo en cuadrícula con foto; crear, ver, editar y borrar recetas. Las de 20 minutos o menos llevan la insignia **Rápida**. |
| 🔎 | **Buscar y filtrar** | Por nombre (sin importar acentos: "champinones" encuentra "champiñones") y por categoría, al mismo tiempo. |
| 💬 | **Asistente de cocina** | Un chat que responde usando tus recetas y te dice en cuál se basó. |
| 🐱 | **El Chef** | Mascota propia animada con Rive: sigue lo que escribes, se baja el gorro al teclear la contraseña, festeja al entrar y manda un beso de chef al guardar una receta. |
| 👤 | **Perfil** | Gafete del usuario en Configuración: foto o inicial, correo, UID, fechas, proveedor y cerrar sesión. |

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
| Autenticación | Google Sign-In (`google_sign_in` 7 en Android, ventana emergente de Firebase en web) | ✅ |
| Imágenes | Supabase Storage | 🔜 planeado |
| Datos | API REST propia (Spring Boot) con `http` | ✅ |
| Animación | Rive 0.14 con data binding (el Chef, mascota propia) | ✅ |

## 🗂 Estructura

```text
lib/
├── main.dart              → inicia Firebase y decide la primera pantalla
├── config/api_config.dart → dirección del backend según el dispositivo
├── theme/app_theme.dart   → colores y formas de la app, tomados del Chef
├── models/recipe.dart     → convierte JSON ↔ objetos Dart (Recipe y Category)
├── services/
│   ├── auth_service.dart  → único punto que habla con Firebase Auth
│   └── recipe_api.dart    → único punto que habla con la API (CRUD y categorías)
├── utils/
│   ├── validators.dart         → reglas del registro (correo y contraseña)
│   ├── recipe_validators.dart  → reglas del formulario (las mismas del backend)
│   ├── recipe_filter.dart      → búsqueda + filtro de categoría
│   └── text_utils.dart         → quitar acentos, partir renglones, numerar pasos
├── screens/
│   ├── recipes_screen.dart       → catálogo: buscador, chips de categoría y cuadrícula
│   ├── recipe_detail_screen.dart → foto grande, ingredientes, pasos, editar y eliminar
│   ├── recipe_form_screen.dart   → un solo formulario para crear y editar
│   └── …                         → login, registro
└── widgets/
    ├── recipe_card.dart        → tarjeta del catálogo, insignia "Rápida", etiquetas
    ├── recipe_image.dart       → foto por URL con respaldo si no carga
    ├── chef_kiss_dialog.dart   → el Chef celebra al guardar
    └── …                       → diálogo de recuperar contraseña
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
flutter test   # reglas de registro, formato de fechas, recetas (JSON, búsqueda, formulario) y tarjetas
```

## 🗺 Roadmap

- [x] Proyecto inicial con `flutter create` (Android y web)
- [x] Credenciales fuera del repositorio desde el primer día
- [x] Login seguro (OWASP) con el Chef, mascota propia hecha con la Rive CLI
- [x] Registro con correo institucional y reglas de contraseña
- [x] Recuperación de contraseña y cierre de sesión
- [x] Lista de recetas con categoría y vista "Reintentar" si el servidor no responde
- [x] Identidad visual: paleta y formas tomadas del Chef (`lib/theme/app_theme.dart`)
- [ ] Tipografía y logo
- [x] Catálogo en cuadrícula con foto, categoría, tiempo, porciones e insignia "Rápida"
- [x] Crear, editar y borrar recetas, con detalle y foto por URL
- [ ] Subir la foto desde el celular a Supabase Storage
- [x] Buscador (sin importar acentos) y filtro por categoría
- [x] Perfil (gafete en Configuración) y Google Sign-In
- [ ] Asistente de cocina
- [x] El Chef manda un beso de chef al guardar una receta
- [ ] Más reacciones del Chef dentro de la app (cargando, lista vacía)

## 🎓 Contexto

Proyecto Integrador de la materia **Desarrollo FrontEnd** (TecDeSoftware), por [Fernando Castro Hernández](https://github.com/Fernando-Castro-Hernandez).
