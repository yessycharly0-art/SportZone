# SportZone

Aplicación móvil de compra de artículos deportivos desarrollada con Flutter. Permite explorar un catálogo por deportes, buscar productos, ver su detalle, marcarlos como favoritos, armar un carrito de compras, pagar y consultar el historial de pedidos. Incluye autenticación con Firebase y un panel de administrador.

Proyecto Final · Aplicaciones Móviles con Flutter
9.º Cuatrimestre · Grupo A · Equipo 5

## Funcionalidades

- **Flujo de entrada:** pantalla de inicio (splash), bienvenida e inicio de sesión / registro con validación de formularios.
- **Autenticación con Firebase:** registro e inicio de sesión con cuentas reales. La sesión se mantiene iniciada al cerrar y volver a abrir la app.
- **Catálogo:** productos de 4 deportes: Fútbol, Basquet, Running y Tenis, con imágenes.
- **Búsqueda y categorías** para encontrar artículos rápidamente.
- **Detalle de producto:** descripción, calificación, reseñas y tallas disponibles.
- **Favoritos:** marca y consulta tus productos preferidos.
- **Carrito de compras:** agrega productos por talla, cambia cantidades y consulta subtotal, envío y total.
- **Pago:** pantalla de pago para finalizar la compra.
- **Perfil de usuario:**
  - Mis pedidos
  - Direcciones de envío
  - Métodos de pago
  - Ayuda y soporte
  - Cierre de sesión (limpia carrito y favoritos de la sesión)
- **Panel de administrador:** disponible solo para usuarios con rol `admin`; permite consultar los pedidos y su detalle.
- **Tema global claro** (fondo blanco) con acento naranja, aplicado a toda la app.

## Tecnologías

- [Flutter](https://flutter.dev) y [Dart](https://dart.dev): desarrollo de la app con una sola base de código.
- [Provider](https://pub.dev/packages/provider): estado compartido (carrito y favoritos).
- [Firebase Authentication](https://firebase.google.com/products/auth): registro, inicio de sesión y sesión persistente.
- [Cloud Firestore](https://firebase.google.com/products/firestore): perfiles de usuario, roles y pedidos.
- Git y GitHub: control de versiones y trabajo en equipo.
- Visual Studio Code: entorno de desarrollo.

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `>=3.13.0 <4.0.0`)
- Chrome o Edge para ejecutar en web, o un emulador / dispositivo Android
- VS Code con las extensiones de **Flutter** y **Dart**

Puedes verificar tu instalación con:

```bash
flutter doctor
```

## Instalación y ejecución

```bash
# 1. Clona el repositorio
git clone https://github.com/yessycharly0-art/SportZone.git
cd SportZone

# 2. Instala las dependencias
flutter pub get

# 3. Ejecuta la app (elige uno)
flutter run -d chrome    # navegador
flutter run -d edge      # navegador Edge
flutter run              # dispositivo o emulador conectado
```

Para correr las pruebas:

```bash
flutter test
```

> **Nota:** si tras clonar aparecen errores de compilación, prueba `flutter clean` y luego `flutter pub get`.
> Si las imágenes nuevas no aparecen, cierra la app por completo y vuelve a ejecutarla: el hot reload no recoge assets nuevos.

## Pantallas

Flujo de navegación:

**Splash → Bienvenida → Inicio de sesión / Registro → Pantalla principal → Detalle → Carrito → Pago**

La pantalla principal incluye una barra de navegación inferior con las secciones:

- **Inicio:** listado de productos.
- **Búsqueda:** búsqueda de productos.
- **Categorías:** productos organizados por deporte.
- **Favoritos:** productos marcados por el usuario.
- **Perfil:** datos del usuario, pedidos, direcciones, métodos de pago, ayuda, panel de administrador (solo admin) y cierre de sesión.

## Arquitectura

La app separa el modelo de datos, el estado y la interfaz:

- **Model:** clases de datos (`Product`, `Sesion`).
- **Provider:** `CartProvider` expone el carrito y los favoritos a la interfaz y notifica los cambios.
- **Screens y widgets:** interfaz de usuario con componentes reutilizables (`ProductCard`, `ProductGrid`, `SportZoneLogo`).

## Estructura del proyecto

```
lib/
├── core/        # Tema global (app_theme) y utilidades de formato
├── models/      # Product y Sesion
├── providers/   # CartProvider (carrito y favoritos)
├── screens/     # Splash, onboarding, auth, inicio, búsqueda, categorías,
│                # favoritos, perfil, detalle, carrito, pago, pedidos,
│                # direcciones, métodos de pago, ayuda, admin y main_shell
├── widgets/     # ProductCard, ProductGrid, SportZoneLogo
└── main.dart    # Punto de entrada
test/
├── product_catalog_test.dart
└── widget_test.dart
```

## Datos y Firebase

- **Autenticación:** Firebase Authentication gestiona el registro, el inicio de sesión y la sesión persistente.
- **Firestore:** guarda el perfil de cada usuario (incluido su `rol`, que habilita el panel de administrador) y los pedidos.
- **Catálogo:** la lista de productos está definida en `lib/models/product.dart`. El modelo `Product` incluye `toMap()` y `Product.fromMap(...)` para guardar y leer documentos de Firestore. Un documento de la colección `productos` tendría esta forma:

```json
{
  "nombre": "Tenis Air Run",
  "categoria": "Running",
  "precio": 1299,
  "descripcion": "Tenis ligeros para correr.",
  "rating": 4.5,
  "resenas": 126,
  "tallas": ["25", "26", "27"],
  "imagenUrl": "https://..."
}
```

## Identidad visual

Fondo blanco con acento naranja para transmitir energía y movimiento.

- Fondo: `#FFFFFF`
- Superficie: `#F3F4F6`
- Naranja (acento): `#E8964A`
- Marrón: `#7A5232`

## Autores

- Carlos López Peña – [@223112082-lang](https://github.com/223112082-lang)
- Diego Ian León Contreras – [@leondiego904](https://github.com/leondiego904)
- Yessenia Martínez Jiménez – [@yessycharly0-art](https://github.com/yessycharly0-art)

Docente: Mario A. Gea Pérez

## Licencia

Proyecto académico con fines educativos.