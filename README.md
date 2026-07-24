# ⭐ ASTRA — Tu plataforma de streaming

App móvil multiplataforma (Android + iOS) construida con Flutter.

---

## 📱 Secciones

| Sección | Contenido |
|---------|-----------|
| 🎌 **Anime** | Catálogo completo vía Jikan/MyAnimeList |
| 📺 **Series** | Todas las series de TV (TMDB) |
| 🎬 **Películas** | Todas las películas de la historia (TMDB) |
| 🧒 **Kids** | Contenido 100% infantil y familiar |
| ☰ **Más** | 🗓️ Próximos Estrenos · Favoritos · Mi Lista · Historial · Descargas · Perfiles · Ajustes |

---

## ✨ Funciones

- 🗓️ **Próximos Estrenos** — fechas reales de estreno con contador de días
- ▶️ Reproductor con selector de calidad y audio
- 🚫 Bloqueador de anuncios integrado
- 📡 Cast to TV (Chromecast · AirPlay · DLNA)
- ⭐ Sistema de calificación (1–10) + reseñas
- 📋 Listas personales: Viendo / Pendiente / Terminado
- 👥 Perfiles múltiples
- 🔔 Notificaciones de nuevos episodios
- 🙈 Modo sin spoilers

---

## 🚀 Paso a paso para instalar en tu celular Android

### Paso 1 — Instalar Flutter
👉 https://docs.flutter.dev/get-started/install

Sigue las instrucciones para tu sistema (Windows · Mac · Linux).

### Paso 2 — Verificar instalación
```bash
flutter doctor
```
Sin errores críticos, listo para continuar.

### Paso 3 — Abrir el proyecto
```bash
cd astra
```

### Paso 4 — Instalar dependencias
```bash
flutter pub get
```

### Paso 5 — Generar el APK

```bash
flutter build apk --release
```

Cuando termine, el archivo APK estará en:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Paso 6 — Instalar en tu celular

**Opción A — Cable USB:**
```bash
flutter install
```
(Necesitas activar "Depuración USB" en tu celular)

**Opción B — Pasar el archivo directo:**
1. Copia `app-release.apk` a tu celular (USB / WhatsApp / Drive)
2. Ábrelo desde el explorador de archivos
3. Si pide permiso para "instalar apps desconocidas" → acéptalo
4. ¡Listo! Busca ASTRA en tu menú

---

## 🍎 Para iOS (iPhone)

Necesitas una Mac con Xcode instalado.

```bash
flutter build ios --release
```

Para distribuir sin App Store usa **AltStore** o **Sideloadly**.

---

## 🔌 APIs

| API | Uso | Key |
|-----|-----|-----|
| **Jikan** (`api.jikan.moe/v4`) | Anime | No requiere |
| **Consumet** (`api.consumet.org`) | Streams anime | No requiere |
| **TMDB** (`api.themoviedb.org/3`) | Series · Películas · Kids | Gratis en themoviedb.org |

> Reemplaza la key de TMDB en `lib/services/tmdb_service.dart` con la tuya para producción.

---

## 🎨 Paleta de colores
- Fondo: `#0D0D0D` (negro)
- Acento: `#E63946` (rojo)
- Card: `#1A1A2E` (azul oscuro)

---

## ⚠️ Aviso legal
ASTRA usa fuentes de streaming de terceros. Úsala bajo tu propia responsabilidad.
