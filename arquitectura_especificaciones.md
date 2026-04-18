# 🚗 SOS Car — Arquitectura y Especificaciones Técnicas

Documento de referencia completo del sistema SOS Car: plataforma de auxilio mecánico
de emergencia con tracking en tiempo real al estilo delivery.

---

## 📋 Índice

1. [Visión general del producto](#1-visión-general-del-producto)
2. [Arquitectura del sistema](#2-arquitectura-del-sistema)
3. [Stack tecnológico](#3-stack-tecnológico)
4. [Modelo de datos](#4-modelo-de-datos)
5. [API REST — Endpoints](#5-api-rest--endpoints)
6. [Lógica de negocio — Flujos](#6-lógica-de-negocio--flujos)
7. [Sistema de tracking en tiempo real](#7-sistema-de-tracking-en-tiempo-real)
8. [App Flutter — Pantallas y navegación](#8-app-flutter--pantallas-y-navegación)
9. [Panel Admin React — Secciones](#9-panel-admin-react--secciones)
10. [Identidad visual y diseño](#10-identidad-visual-y-diseño)
11. [Seguridad y autenticación](#11-seguridad-y-autenticación)
12. [Infraestructura y despliegue](#12-infraestructura-y-despliegue)
13. [Especialidades y catálogo de servicios](#13-especialidades-y-catálogo-de-servicios)
14. [Diferencias respecto a KORA (proyecto base)](#14-diferencias-respecto-a-kora-proyecto-base)

---

## 1. Visión general del producto

**SOS Car** es una plataforma de **auxilio mecánico de emergencia** que conecta a
conductores con vehículos averiados con mecánicos verificados en su zona.

El modelo de negocio sigue la **lógica delivery**: el mecánico se desplaza hasta
el vehículo varado del cliente (no a un taller), y el cliente puede seguir en un
mapa en tiempo real el recorrido del mecánico hasta llegar.

### Actores del sistema

| Actor       | Descripción                                                       |
|-------------|-------------------------------------------------------------------|
| **Cliente** | Conductor que solicita auxilio desde la app móvil                 |
| **Mecánico**| Profesional verificado que acepta y atiende las solicitudes        |
| **Admin**   | Operador del panel web que verifica mecánicos y monitorea el mapa |

### Propuesta de valor

- Cliente activa el **botón SOS** → sistema muestra mecánicos disponibles
- Cliente envía su **ubicación GPS**, tipo de problema y datos del vehículo
- Mecánico acepta → el cliente ve el **mapa en tiempo real** con el mecánico acercándose
- Servicio completado → cliente **califica** al mecánico (1–5 estrellas)
- Admin controla la **calidad** verificando documentos antes de que el mecánico pueda operar

---

## 2. Arquitectura del sistema

```
┌─────────────────────────────────────────────────────────────────┐
│                        CLIENTES MÓVILES                         │
│                   Flutter App (Android / iOS)                   │
└────────────────────────────┬────────────────────────────────────┘
                             │ HTTP REST / JSON
                             │ JWT Bearer Token
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    PANEL ADMINISTRACIÓN                          │
│               React + Vite + TailwindCSS + Leaflet              │
└────────────────────────────┬────────────────────────────────────┘
                             │ HTTP REST / JSON
                             │ JWT Bearer Token
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       BACKEND API                               │
│              Node.js + Express + Prisma ORM                     │
│                                                                 │
│  /api/auth          →  Autenticación (JWT)                      │
│  /api/mechanics     →  CRUD mecánicos                           │
│  /api/clients       →  CRUD clientes                            │
│  /api/requests      →  Gestión de solicitudes                   │
│  /api/tracking      →  GPS en tiempo real                       │
│  /api/admin         →  Panel administrativo                     │
│  /uploads           →  Fotos estáticas (CI, rostro)             │
└────────────────────────────┬────────────────────────────────────┘
                             │ Prisma Client (SQL)
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                     BASE DE DATOS                               │
│                    PostgreSQL 16                                │
│                                                                 │
│  clients · mechanics · mechanic_specialties                    │
│  mechanic_services · service_requests · admins                 │
└─────────────────────────────────────────────────────────────────┘
```

### Comunicación en tiempo real (Tracking)

El sistema usa **polling HTTP** (no WebSockets) para el tracking:

```
Mecánico (Flutter)                     Cliente (Flutter)
      │                                       │
      │  PUT /api/tracking/location           │
      │  cada vez que se mueve ≥ 10 metros    │
      │  ──────────────────────────────────►  │
      │                                       │
      │                         GET /api/tracking/mechanic/:id
      │                         cada 5 segundos (Timer.periodic)
      │  ◄──────────────────────────────────  │
      │                                       │
      │                         Actualiza mapa Flutter
```

---

## 3. Stack tecnológico

### Backend API

| Componente    | Tecnología              | Versión   | Justificación                                   |
|---------------|-------------------------|-----------|------------------------------------------------|
| Runtime       | Node.js                 | 20 LTS    | Asíncrono, ideal para APIs con muchas conexiones|
| Framework     | Express.js              | 4.x       | Minimalista, flexible, ampliamente documentado  |
| ORM           | Prisma                  | 5.x       | Type-safe, migraciones automáticas, Prisma Studio|
| Base de datos | PostgreSQL              | 16        | ACID, soporte JSON, confiable en producción     |
| Autenticación | JWT (jsonwebtoken)      | 9.x       | Stateless, compatible con apps móviles          |
| Contraseñas   | bcryptjs                | 2.4.x     | Hash seguro con sal                             |
| Archivos      | Multer                  | 1.4.x     | Subida de fotos de documentos                   |
| CORS          | cors                    | 2.x       | Permitir origen del panel admin y app           |

### App Móvil

| Componente      | Tecnología              | Versión   | Justificación                                   |
|-----------------|-------------------------|-----------|------------------------------------------------|
| Framework       | Flutter                 | 3.22+     | Una base de código → Android e iOS              |
| Lenguaje        | Dart                    | 3.4+      | Type-safe, AOT compiled, alto rendimiento       |
| Navegación      | go_router               | 14.x      | Declarativo, deep links, fácil de escalar       |
| State           | Provider                | 6.x       | Simple, ligero, sin boilerplate excesivo        |
| HTTP            | http                    | 1.2.x     | Oficial de Dart, suficiente para REST           |
| Mapas           | flutter_map + latlong2  | 7.x       | OpenStreetMap — GRATUITO, sin API key           |
| GPS             | geolocator              | 13.x      | Permisos, stream de posición, alta precisión    |
| Fuentes         | google_fonts            | 6.x       | Poppins (display) integrado                     |
| Imágenes red    | cached_network_image    | 3.4.x     | Cache automático de imágenes de perfil          |
| Persistencia    | shared_preferences      | 2.x       | Token JWT y datos de sesión                     |

### Panel Admin

| Componente    | Tecnología              | Versión   | Justificación                                   |
|---------------|-------------------------|-----------|------------------------------------------------|
| Framework     | React                   | 18.x      | Componentes reutilizables, ecosistema maduro    |
| Build tool    | Vite                    | 6.x       | HMR ultrarrápido, build optimizado             |
| Estilos       | TailwindCSS             | 3.x       | Utility-first, consistencia sin CSS custom      |
| Íconos        | lucide-react            | 0.469.x   | SVG, ligero, coherente                          |
| Mapas         | Leaflet.js              | 1.9.x     | OpenStreetMap — GRATUITO, sin API key           |
| HTTP          | axios                   | 1.7.x     | Interceptors para JWT, manejo de errores        |
| Router        | react-router-dom        | 7.x       | SPA navigation, rutas protegidas               |
| Fuentes       | Inter + Poppins         | Google    | Inter (body) + Poppins (display/headings)       |

### Infraestructura

| Componente     | Tecnología              |
|----------------|-------------------------|
| Contenedores   | Docker + Docker Compose  |
| Web server     | Nginx (proxy + static)  |
| Imágenes base  | node:20-alpine / nginx:alpine / postgres:16-alpine |

---

## 4. Modelo de datos

### Diagrama de relaciones

```
clients ──────────────────────┐
    │                         │
    │ 1:N                     │
    ▼                         │
service_requests ─────────────┤ (clientId FK)
    │                         │
    │ N:1                     │ (mechanicId FK opcional)
    ▼                         │
mechanics ────────────────────┘
    │
    ├── mechanic_specialties  (N:M implícito)
    └── mechanic_services     (1:N)

admins  (independiente)
```

### Tabla: `clients`

| Campo          | Tipo      | Descripción                        |
|----------------|-----------|------------------------------------|
| id             | UUID PK   | Identificador único                |
| full_name      | String    | Nombre completo                    |
| email          | String UQ | Email de acceso (único)            |
| phone          | String?   | Teléfono de contacto               |
| city           | String?   | Ciudad de residencia               |
| address        | String?   | Dirección                          |
| password_hash  | String    | Contraseña hasheada con bcrypt     |
| is_active      | Boolean   | Si la cuenta está activa           |
| created_at     | DateTime  | Fecha de registro                  |

### Tabla: `mechanics`

| Campo                | Tipo      | Descripción                              |
|----------------------|-----------|------------------------------------------|
| id                   | UUID PK   | Identificador único                      |
| full_name            | String    | Nombre completo                          |
| email                | String UQ | Email de acceso                          |
| phone                | String?   | Celular de contacto                      |
| city / address       | String?   | Ubicación base                           |
| ci_number            | String UQ | Cédula de identidad boliviana            |
| birth_date           | String?   | Fecha de nacimiento                      |
| gender               | String?   | Género                                   |
| zone                 | String?   | Zona de trabajo                          |
| work_radius_km       | Int       | Radio de atención en km (default: 15)    |
| experience_years     | String?   | Años de experiencia                      |
| bio                  | String?   | Descripción personal                     |
| hourly_rate          | Float?    | Tarifa por hora en Bs                    |
| availability_days    | String?   | Días disponibles (ej: "Lun-Vie")         |
| availability_hours   | String?   | Horario (ej: "08:00-20:00")              |
| has_criminal_record  | Boolean   | Antecedentes penales (declaración)       |
| license_number       | String?   | Número de licencia de conducir           |
| rating               | Float     | Promedio de calificaciones (0.0–5.0)     |
| total_services       | Int       | Servicios asignados total                |
| jobs_completed       | Int       | Servicios completados total              |
| is_verified          | Boolean   | Aprobado por admin                       |
| is_available         | Boolean   | Toggle disponibilidad (switch en la app) |
| profile_image_url    | String?   | URL foto de perfil                       |
| face_photo_path      | String?   | URL foto de rostro (verificación)        |
| id_front_photo_path  | String?   | URL CI frontal                           |
| id_back_photo_path   | String?   | URL CI trasero                           |
| latitude / longitude | Float?    | Última posición GPS conocida             |
| location_updated_at  | DateTime? | Timestamp del último ping GPS            |
| verification_status  | String    | `pending` / `approved` / `rejected`      |
| rejection_reason     | String?   | Motivo de rechazo (si aplica)            |
| verified_at          | DateTime? | Cuándo fue aprobado                      |
| verified_by_id       | String?   | ID del admin que verificó                |
| password_hash        | String    | Contraseña hasheada                      |
| created_at           | DateTime  | Fecha de registro                        |

### Tabla: `mechanic_specialties`

PK compuesta: `(mechanic_id, specialty_id)`

Valores de `specialty_id`:
- `llantas`, `bateria`, `motor`, `frenos`, `carroceria`
- `diagnostico`, `remolque`, `combustible`, `electrico_automotriz`

### Tabla: `mechanic_services`

| Campo             | Tipo    | Descripción                          |
|-------------------|---------|--------------------------------------|
| id                | UUID PK |                                      |
| mechanic_id       | UUID FK | Referencia al mecánico               |
| service_id        | String  | Slug del servicio (ej: `cambio_llanta`) |
| name              | String  | Nombre legible                       |
| price             | Float   | Precio en Bolivianos                 |
| market_min_price  | Float?  | Referencia mínima del mercado        |
| market_max_price  | Float?  | Referencia máxima del mercado        |
| estimated_minutes | Int?    | Duración estimada del servicio       |
| created_at        | DateTime|                                      |

### Tabla: `service_requests`

| Campo           | Tipo      | Descripción                                      |
|-----------------|-----------|--------------------------------------------------|
| id              | UUID PK   |                                                  |
| client_id       | UUID FK   | Cliente que solicita                             |
| mechanic_id     | UUID FK?  | Mecánico asignado (nulo hasta que acepta)        |
| service_id      | String?   | Slug del servicio solicitado                     |
| description     | String?   | Descripción libre del problema                   |
| address         | String?   | Dirección textual del vehículo                   |
| latitude        | Float?    | GPS del vehículo varado (CLIENTE)                |
| longitude       | Float?    |                                                  |
| vehicle_type    | String?   | `auto` / `moto` / `camion` / `furgoneta`         |
| license_plate   | String?   | Placa del vehículo                               |
| vehicle_brand   | String?   | Marca (ej: Toyota)                               |
| vehicle_model   | String?   | Modelo (ej: Corolla)                             |
| vehicle_year    | String?   | Año (ej: 2019)                                   |
| problem_type    | String?   | `llanta`/`bateria`/`motor`/`combustible`/`otro`  |
| **status**      | String    | Ver estados abajo                                |
| agreed_price    | Float?    | Precio acordado entre cliente y mecánico         |
| is_emergency    | Boolean   | Si se marcó como emergencia urgente              |
| rating          | Int?      | Calificación del cliente (1–5)                   |
| review          | String?   | Comentario escrito del cliente                   |
| created_at      | DateTime  | Cuándo se creó la solicitud                      |
| accepted_at     | DateTime? | Cuándo el mecánico aceptó                        |
| arrived_at      | DateTime? | Cuándo el mecánico marcó "llegué"                |
| completed_at    | DateTime? | Cuándo se marcó como completado                  |

### Estados de `service_requests.status`

```
pending
  │
  ▼ (mecánico acepta)
accepted
  │
  ▼ (mecánico sale)
on_the_way     ← tracking GPS activo aquí
  │
  ▼ (mecánico llega)
arrived
  │
  ▼ (inicia el trabajo)
in_progress
  │
  ▼ (trabajo terminado)
completed      ← cliente puede calificar aquí

En cualquier punto: → cancelled
```

### Tabla: `admins`

| Campo         | Tipo    | Descripción                              |
|---------------|---------|------------------------------------------|
| id            | UUID PK |                                          |
| name          | String? | Nombre del administrador                 |
| email         | String UQ | Email de acceso                        |
| password_hash | String  |                                          |
| role          | String  | `superadmin` / `admin` / `moderator`     |
| created_at    | DateTime|                                          |

---

## 5. API REST — Endpoints

Base URL: `http://localhost:3001/api`

### Auth — `/api/auth`

| Método | Endpoint                       | Auth | Descripción                          |
|--------|--------------------------------|------|--------------------------------------|
| POST   | `/auth/client/register`        | —    | Registro de cliente                  |
| POST   | `/auth/client/login`           | —    | Login cliente → token JWT            |
| POST   | `/auth/mechanic/register`      | —    | Registro mecánico (multipart + fotos)|
| POST   | `/auth/mechanic/login`         | —    | Login mecánico → token JWT           |
| POST   | `/auth/admin/login`            | —    | Login admin → token JWT              |

**Registro mecánico** (multipart/form-data):
- Campos de texto: `full_name`, `email`, `phone`, `city`, `address`, `password`, `ci_number`, `birth_date`, `gender`, `zone`, `work_radius_km`, `experience_years`, `bio`, `hourly_rate`, `availability_days`, `availability_hours`, `has_criminal_record`, `license_number`
- JSON strings: `specialties` (array), `services` (array de objetos)
- Archivos: `profile_image`, `face_photo`, `id_front`, `id_back`

---

### Mecánicos — `/api/mechanics`

| Método | Endpoint                        | Auth     | Descripción                          |
|--------|---------------------------------|----------|--------------------------------------|
| GET    | `/mechanics`                    | —        | Lista pública de mecánicos verificados|
| GET    | `/mechanics?city=X&specialty=Y` | —        | Filtrar por ciudad/especialidad      |
| GET    | `/mechanics/:id`                | —        | Detalle de un mecánico               |
| PUT    | `/mechanics/me/availability`    | mechanic | Toggle disponibilidad (true/false)   |

**Query params** en GET `/mechanics`:
- `city` — filtra por ciudad (case-insensitive)
- `specialty` — filtra por specialty_id
- `available=true` — solo mecánicos disponibles

---

### Clientes — `/api/clients`

| Método | Endpoint        | Auth   | Descripción              |
|--------|-----------------|--------|--------------------------|
| GET    | `/clients/me`   | client | Perfil del cliente actual|

---

### Solicitudes — `/api/requests`

| Método | Endpoint                    | Auth     | Descripción                            |
|--------|-----------------------------|----------|----------------------------------------|
| POST   | `/requests`                 | client   | Crear solicitud de auxilio             |
| GET    | `/requests/my`              | any      | Mis solicitudes (cliente o mecánico)   |
| PUT    | `/requests/:id/accept`      | mechanic | Mecánico acepta la solicitud           |
| PUT    | `/requests/:id/on-way`      | mechanic | Mecánico marca "en camino"             |
| PUT    | `/requests/:id/arrived`     | mechanic | Mecánico marca "llegué"                |
| PUT    | `/requests/:id/complete`    | any      | Marcar servicio como completado        |
| PUT    | `/requests/:id/cancel`      | any      | Cancelar solicitud                     |
| POST   | `/requests/:id/review`      | client   | Cliente califica (rating + review)     |

**Body POST /requests**:
```json
{
  "mechanic_id": "uuid-opcional",
  "service_id": "cambio_llanta",
  "description": "Llanta delantera pinchada",
  "address": "Av. Banzer km 5",
  "latitude": -17.7833,
  "longitude": -63.1821,
  "agreed_price": 80,
  "vehicle_type": "auto",
  "license_plate": "ABC-1234",
  "vehicle_brand": "Toyota",
  "vehicle_model": "Corolla",
  "vehicle_year": "2019",
  "problem_type": "llanta",
  "is_emergency": true
}
```

---

### Tracking — `/api/tracking`

| Método | Endpoint                    | Auth     | Descripción                               |
|--------|-----------------------------|----------|-------------------------------------------|
| PUT    | `/tracking/location`        | mechanic | Mecánico actualiza su GPS                 |
| GET    | `/tracking/mechanic/:id`    | any      | Obtener posición actual de un mecánico    |
| GET    | `/tracking/live`            | admin    | Todos los mecánicos activos + trabajos    |

**PUT /tracking/location** (body):
```json
{ "latitude": -17.7950, "longitude": -63.1821 }
```

**GET /tracking/live** (respuesta):
```json
{
  "mechanics": [
    {
      "id": "uuid",
      "fullName": "Carlos Rojas",
      "latitude": -17.7950,
      "longitude": -63.1821,
      "locationUpdatedAt": "2025-04-11T15:30:00Z",
      "rating": 4.8,
      "specialties": [{"specialtyId": "motor"}, {"specialtyId": "frenos"}]
    }
  ],
  "activeJobs": [
    {
      "id": "uuid",
      "status": "on_the_way",
      "isEmergency": true,
      "latitude": -17.8000,   "longitude": -63.1900,  // ubicación del cliente
      "vehicleType": "auto",  "vehicleBrand": "Toyota",
      "problemType": "llanta",
      "client":   { "fullName": "Juan Pérez", "phone": "77712345" },
      "mechanic": { "fullName": "Carlos Rojas", "latitude": -17.7950, "longitude": -63.1821 }
    }
  ]
}
```

---

### Admin — `/api/admin`

| Método | Endpoint                        | Auth  | Descripción                           |
|--------|---------------------------------|-------|---------------------------------------|
| GET    | `/admin/stats`                  | admin | KPIs generales del sistema            |
| GET    | `/admin/mechanics`              | admin | Lista de mecánicos con filtros        |
| GET    | `/admin/mechanics?status=pending` | admin | Solo mecánicos pendientes           |
| PUT    | `/admin/mechanics/:id/verify`   | admin | Aprobar o rechazar mecánico           |
| GET    | `/admin/clients`                | admin | Lista de clientes                     |
| GET    | `/admin/requests`               | admin | Lista de solicitudes                  |
| GET    | `/admin/requests?status=active` | admin | Filtrar por estado                    |

**PUT /admin/mechanics/:id/verify** (body):
```json
{
  "action": "approve",
  "rejection_reason": ""
}
// o
{
  "action": "reject",
  "rejection_reason": "Documentos borrosos, enviar nuevamente"
}
```

---

## 6. Lógica de negocio — Flujos

### Flujo completo: Solicitud de auxilio

```
1. Cliente abre la app → Splash → Home cliente
2. Pulsa botón SOS rojo "¡Pedir Auxilio Ya!"
3. App obtiene GPS del dispositivo (Geolocator)
4. Cliente selecciona:
   - Tipo de problema (llanta, batería, motor, combustible, otro)
   - Tipo de vehículo + placa + marca + modelo
   - Descripción libre (opcional)
   - Si es emergencia urgente (toggle)
5. POST /api/requests → crea solicitud con status=pending
6. Sistema muestra mecánicos disponibles cerca (GET /mechanics?available=true)
7. Cliente puede elegir un mecánico específico o dejar que el sistema asigne

── Desde el lado del mecánico ──
8. Mecánico ve nueva solicitud en su tab "Trabajos"
9. Acepta: PUT /api/requests/:id/accept → status=accepted
10. Mecánico sale: PUT /api/requests/:id/on-way → status=on_the_way
11. App mecánico activa el GPS stream (TrackingProvider.startSendingLocation)
12. Cada ≥10 metros: PUT /api/tracking/location actualiza lat/lng del mecánico

── Desde el lado del cliente ──
13. App cliente hace polling cada 5s a GET /api/tracking/mechanic/:id
14. Mapa actualiza el marcador del mecánico en tiempo real
15. Se muestra ETA (distancia / 30 km/h) y distancia restante

── Llegada y servicio ──
16. Mecánico llega: PUT /api/requests/:id/arrived → status=arrived
17. Mecánico inicia trabajo (si aplica): status=in_progress
18. Mecánico termina: PUT /api/requests/:id/complete → status=completed
19. Se incrementa jobs_completed del mecánico automáticamente

── Calificación ──
20. Cliente recibe notificación de completado
21. POST /api/requests/:id/review { rating: 5, review: "Excelente servicio" }
22. Sistema recalcula rating promedio del mecánico
```

### Flujo de verificación de mecánicos

```
1. Mecánico se registra (3 pasos):
   Paso 1: datos personales + CI + contraseña
   Paso 2: especialidades (selección múltiple)
   Paso 3: bio + experiencia + tarifa

2. Estado inicial: verificationStatus = "pending"
3. Mecánico puede iniciar sesión pero ve pantalla de "verificación pendiente"

4. Admin recibe la solicitud en panel web:
   - Ve foto de perfil, CI frontal/trasero, foto de rostro
   - Revisa especialidades y datos

5. Admin aprueba: PUT /admin/mechanics/:id/verify { action: "approve" }
   → isVerified = true, verificationStatus = "approved"
   → Mecánico puede ver el panel completo y recibir trabajos

6. O rechaza con motivo: { action: "reject", rejection_reason: "..." }
   → Mecánico debe volver a registrarse con documentos correctos
```

### Cálculo del rating

Cada vez que un cliente califica:
1. Se guarda `rating` (1–5) en `service_requests`
2. Se recalcula el promedio de TODAS las calificaciones del mecánico:
   ```sql
   SELECT AVG(rating) FROM service_requests
   WHERE mechanic_id = :id AND rating IS NOT NULL
   ```
3. Se actualiza `mechanics.rating` con ese promedio

---

## 7. Sistema de tracking en tiempo real

### Mecánico → Backend

El `TrackingProvider` de Flutter usa `Geolocator.getPositionStream()`:

```dart
const settings = LocationSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 10,  // solo enviar si se movió ≥ 10 metros
);

_positionStream = Geolocator.getPositionStream(settings).listen((pos) async {
  await _api.sendLocation(pos.latitude, pos.longitude);
  // PUT /api/tracking/location
});
```

El backend actualiza en la base de datos:
```sql
UPDATE mechanics
SET latitude = ?, longitude = ?, location_updated_at = NOW()
WHERE id = ?
```

### Cliente → recibe ubicación del mecánico

El cliente hace polling con `Timer.periodic`:

```dart
_pollingTimer = Timer.periodic(Duration(seconds: 5), (_) async {
  final data = await _api.getMechanicLocation(mechanicId);
  // GET /api/tracking/mechanic/:id
  _mechanicLocation = LatLng(data['latitude'], data['longitude']);
  notifyListeners(); // actualiza el mapa
});
```

### Admin → mapa live

El panel admin usa `setInterval` en JavaScript:

```javascript
setInterval(() => {
  api.get('/tracking/live').then(({ data }) => {
    updateMarkers(data);  // mueve marcadores en el mapa Leaflet
  });
}, 5000);
```

El endpoint `/tracking/live` filtra solo mecánicos con GPS actualizado en los últimos **10 minutos** (`location_updated_at >= NOW() - 10min`).

### ETA estimado

```dart
double? get distanceKm {
  const calc = Distance();
  return calc.as(LengthUnit.Kilometer, mechanicLocation!, clientLocation!);
}

int? get etaMinutes {
  // Velocidad promedio urbana: 30 km/h
  return ((distanceKm! / 30) * 60).ceil();
}
```

---

## 8. App Flutter — Pantallas y navegación

### Mapa de rutas (GoRouter)

```
/                        → SplashScreen
├── /role                → RoleSelectionScreen (elegir: cliente o mecánico)
│
├── /client/login        → ClientLoginScreen
├── /client/register     → ClientRegisterScreen
├── /client/home         → ClientHomeScreen
│   ├── Tab 0: HomeTab (botón SOS, grid servicios, mecánicos destacados)
│   ├── Tab 1: SearchTab (buscar mecánicos)
│   └── Tab 2: ProfileTab (datos usuario)
└── /client/tracking     → ClientTrackingScreen (mapa con mecánico en tiempo real)
│   extra: { requestId, mechanicId }
│
├── /mechanic/login      → MechanicLoginScreen
├── /mechanic/register   → MechanicRegisterScreen (3 pasos)
├── /mechanic/home       → MechanicHomeScreen
│   ├── Si status=pending → PendingVerificationScreen
│   ├── Tab 0: DashboardTab (toggle disponibilidad, stats, especialidades)
│   ├── Tab 1: RequestsTab (trabajos activos)
│   └── Tab 2: ProfileTab (datos mecánico)
└── /mechanic/tracking   → MechanicTrackingScreen (navegar al cliente)
    extra: { requestId, clientLat, clientLng }
```

### Widgets compartidos

| Widget              | Descripción                                |
|---------------------|--------------------------------------------|
| `SplashScreen`      | Logo animado + auto-login desde SharedPrefs|
| `_PulsingMarker`    | Marcador GPS pulsante (cliente en mapa)    |
| `_MechanicMarker`   | Marcador del mecánico en mapa              |
| `_AvailabilityToggle` | Switch disponible/no disponible          |
| `_SosEmergencyButton` | Botón rojo llamativo del cliente          |

---

## 9. Panel Admin React — Secciones

### LoginPage
- Panel dividido (izquierda decorativa con features, derecha formulario)
- Validación con mensajes de error inline
- Redirección automática si ya hay token

### DashboardPage
- 4 KPI cards: Clientes, Mecánicos aprobados, Trabajos activos, Completados
- Barras de progreso: estado de mecánicos (aprobados/pendientes/rechazados)
- Cards de resumen: emergencias, completados, en proceso del día

### MechanicsPage
- Tabla paginada con búsqueda por nombre/email
- Filtros: Todos / Pendiente / Aprobado / Rechazado
- Modal de detalle con foto y documentos
- Botones Aprobar / Rechazar (con actualización instantánea)
- Badges de especialidades coloreados

### ClientsPage
- Tabla con avatar (inicial del nombre), ciudad, teléfono
- Contador de solicitudes por cliente
- Badge activo/inactivo

### RequestsPage
- Cards de solicitudes (más visual que tabla)
- Badge de emergencia parpadeante en rojo
- Info del vehículo: marca, modelo, placa, tipo de problema
- Filtros por estado
- Rating mostrado cuando existe

### MapaPage (Mapa Live)
- Mapa Leaflet centrado en Santa Cruz, Bolivia
- Íconos emoji para mecánicos (🔧) y vehículos (🚗)
- Ícono especial 🆘 para emergencias (más grande, borde rojo)
- Líneas punteadas entre mecánico y cliente
- Popups con info completa al hacer clic
- Toggle para pausar/reanudar auto-refresh
- Contador de mecánicos activos y trabajos en curso

---

## 10. Identidad visual y diseño

### Paleta de colores (logo Auto Service)

```
Verde oscuro    #1B5E20   Headers, fondos de sección
Verde principal #2E7D32   Botones primarios, acentos
Verde medio     #43A047   Hover states, gradientes
Verde claro     #81C784   Texto sobre fondos oscuros
Verde surface   #E8F5E9   Fondos de chips y etiquetas

Carbón          #1C1C1E   Sidebar admin, header mecánico
Dark slate      #263238   Gradientes oscuros
Dark gray       #37474F   Texto secundario

Rojo emergencia #C62828   Botón SOS, alertas de emergencia
Rojo oscuro     #D32F2F   Gradiente emergencia

Blanco          #FFFFFF   Superficies, tarjetas
Gris claro      #F5F5F5   Fondo de pantallas
Gris borde      #ECEFF1   Bordes de inputs y cards
Gris medio      #90A4AE   Placeholders, texto terciario

Naranja warning #FF8F00   Alertas de advertencia
```

### Tipografía

- **Poppins** — Títulos, nombres, elementos de marca (fontWeight 600–800)
- **Inter** — Cuerpo de texto en el panel admin (fontWeight 400–600)

### Radios de borde (Flutter)

- Cards principales: `BorderRadius.circular(16)`
- Botones: `BorderRadius.circular(14)`
- Inputs: `BorderRadius.circular(12)`
- Chips/badges: `BorderRadius.circular(8)`
- Avatares: `shape: BoxShape.circle`

### Radios de borde (Admin React)

- Cards: `rounded-2xl` (16px)
- Botones: `rounded-xl` (12px)
- Inputs: `rounded-xl` (12px)
- Badges: `rounded-full`
- Sidebar items: `rounded-xl` (12px)

### Diferenciación de roles (app)

| Rol      | Paleta header   | Fondo sidebar |
|----------|-----------------|---------------|
| Cliente  | Verde `#1B5E20` | —             |
| Mecánico | Carbón `#1C1C1E`| —             |
| Admin    | —               | Carbón `#1C1C1E` |

---

## 11. Seguridad y autenticación

### JWT (JSON Web Token)

```
Payload del token:
{
  "id":   "uuid-del-usuario",
  "role": "client" | "mechanic" | "admin" | "superadmin"
}

Expiración: 7 días (configurable con JWT_EXPIRES_IN)
```

### Middleware de autenticación

```javascript
// authMiddleware — para clientes y mecánicos
// Verifica el token y agrega req.user al request

// adminMiddleware — solo para admins
// Verifica que el rol sea "admin", "superadmin" o "moderator"
```

### Contraseñas

- Hash con `bcryptjs` + sal de 10 rounds
- No se almacena la contraseña en texto plano en ningún momento

### Subida de archivos (fotos)

- Solo se aceptan archivos con `mimetype.startsWith('image/')`
- Tamaño máximo configurable (`MAX_FILE_SIZE_MB`, default 5 MB)
- Se guardan con nombre aleatorio para evitar colisiones:
  `${Date.now()}_${random}.ext`
- Servidas como archivos estáticos desde `/uploads`

### CORS

En desarrollo: `origin: '*'` (cualquier origen)

En producción recomendar:
```javascript
cors({ origin: ['https://admin.tudominio.com'] })
```

---

## 12. Infraestructura y despliegue

### Contenedores Docker

| Contenedor        | Imagen base        | Puerto | Descripción          |
|-------------------|--------------------|--------|----------------------|
| `soscar_db`       | postgres:16-alpine | 5432   | Base de datos        |
| `soscar_backend`  | node:20-alpine     | 3001   | API REST             |
| `soscar_admin`    | nginx:alpine       | 80     | Panel admin buildeado|

### Volúmenes persistentes

- `postgres_data` — Datos de PostgreSQL (no se pierden al reiniciar)
- `uploads_data` — Fotos subidas por los mecánicos

### Health check

PostgreSQL incluye healthcheck para que el backend no arranque hasta que la DB esté lista:
```yaml
healthcheck:
  test: ["CMD-SHELL", "pg_isready -U soscar_user -d soscar_db"]
  interval: 10s
  timeout: 5s
  retries: 5
```

### Arquitectura recomendada en VPS

```
Internet
   │
   ▼
Nginx (puerto 80/443)
   ├── admin.tudominio.com  → proxy :5174 (panel admin)
   └── api.tudominio.com    → proxy :3001 (API backend)

Docker Compose
   ├── soscar_backend  :3001
   ├── soscar_admin    :5174 (nginx interno sirviendo dist/)
   └── soscar_db       :5432 (solo interno)
```

---

## 13. Especialidades y catálogo de servicios

### Especialidades disponibles

| ID                    | Nombre     | Emoji | Descripción                          |
|-----------------------|------------|-------|--------------------------------------|
| `llantas`             | Llantas    | 🛞   | Cambio y reparación de neumáticos    |
| `bateria`             | Batería    | 🔋   | Arranque y reemplazo de batería      |
| `motor`               | Motor      | ⚙️   | Diagnóstico y reparación de motor    |
| `frenos`              | Frenos     | 🛑   | Pastillas, discos y sistema de frenos|
| `carroceria`          | Carrocería | 🚗   | Golpes, pintura y chapa              |
| `diagnostico`         | Diagnóstico| 🔍   | Scanner electrónico OBD              |
| `remolque`            | Remolque   | 🚛   | Servicio de grúa y remolque          |
| `combustible`         | Combustible| ⛽   | Abastecimiento de emergencia         |
| `electrico_automotriz`| Eléctrico  | ⚡   | Sistema eléctrico del vehículo       |

### Tipos de problema (solicitud)

| ID           | Label                  | Emoji |
|--------------|------------------------|-------|
| `llanta`     | Llanta pinchada        | 🛞   |
| `bateria`    | Batería descargada     | 🔋   |
| `motor`      | Falla de motor         | ⚙️   |
| `combustible`| Sin combustible        | ⛽   |
| `frenos`     | Problema de frenos     | 🛑   |
| `otro`       | Otro problema          | 🔧   |

### Tipos de vehículo

`auto` | `moto` | `camion` | `furgoneta`

---

## 14. Diferencias respecto a KORA (proyecto base)

SOS Car fue diseñado tomando la arquitectura de **KORA** (plataforma de servicios
técnicos para electricistas, camaristas y técnicos de aire acondicionado) como base,
con las siguientes adaptaciones:

| Aspecto                 | KORA                             | SOS Car                              |
|-------------------------|----------------------------------|--------------------------------------|
| **Rubro**               | Eléctrica, cámaras, A/C          | Mecánica automotriz de emergencia    |
| **Modelo**              | Cliente va al técnico / coordina | Mecánico va al vehículo varado       |
| **Urgencia**            | Servicios programables           | Emergencias en carretera / calle     |
| **Botón principal**     | Grid de servicios                | Botón SOS rojo de emergencia         |
| **Profesional**         | `Technician`                     | `Mechanic`                           |
| **Categorías**          | electricidad, cámaras, A/C       | llantas, motor, frenos, batería, etc.|
| **Verificación extra**  | `rejapNumber` (REJAP)            | `licenseNumber` (licencia conducir)  |
| **ServiceRequest**      | Sin datos de vehículo            | vehicleType, plate, brand, problem   |
| **Estados extra**       | No tiene `arrived`               | `arrived` entre on_the_way e in_progress |
| **ETA velocidad**       | 25 km/h (técnico en moto/pie)    | 30 km/h (mecánico en vehículo)       |
| **Paleta**              | Azul marino `#304D6D`            | Verde oscuro `#1B5E20` + carbón      |
| **Emergencias**         | No contempladas                  | Campo `isEmergency` + UI especial    |
| **Mapa admin**          | Solo íconos de color             | Íconos emoji + emergencias parpadeantes|
| **Login panel**         | Formulario simple                | Panel dividido izquierda/derecha     |
| **Dashboard**           | Stats simples                    | Barras de progreso + cards por tipo  |

---

*Documento generado: Abril 2025 — SOS Car v1.0.0*
