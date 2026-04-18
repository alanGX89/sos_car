# 🚗 SOS Car — Auxilio mecánico en tiempo real

Plataforma de mecánica de emergencia con tracking tipo delivery.  
El mecánico va hasta el vehículo varado del cliente y el cliente puede seguirlo en el mapa en tiempo real.

---

## Stack tecnológico

| Capa         | Tecnología                       |
|--------------|----------------------------------|
| Backend API  | Node.js + Express + Prisma ORM   |
| Base de datos| PostgreSQL 16                    |
| App móvil    | Flutter (Android + iOS)          |
| Panel admin  | React + Vite + TailwindCSS       |
| Mapas        | OpenStreetMap + Leaflet (gratis) |
| GPS          | Geolocator (Flutter)             |
| Auth         | JWT                              |
| Infra        | Docker + docker-compose          |

---

## Paleta de colores (logo Auto Service)

| Color          | Hex       | Uso                         |
|----------------|-----------|-----------------------------|
| Verde oscuro   | `#1B5E20` | Headers, botones primarios  |
| Verde principal| `#2E7D32` | Acento principal            |
| Verde medio    | `#43A047` | Elementos secundarios       |
| Verde claro    | `#81C784` | Texto sobre oscuros         |
| Carbón        | `#1C1C1E` | Sidebar admin, header mecánico |
| Dark Slate    | `#263238` | Gradientes oscuros          |
| Rojo emergencia| `#C62828` | Botón SOS, alertas          |

---

## Flujo de negocio

```
Cliente varado → Pulsa botón SOS → Envía GPS + tipo problema + vehículo
      ↓
Sistema busca mecánicos disponibles cerca
      ↓
Mecánico recibe alerta → Acepta → Pone "En camino"
      ↓
Cliente ve mapa: mecánico se mueve hacia él en tiempo real
      ↓
Mecánico llega → "Llegué" → Realiza servicio
      ↓
Mecánico marca "Completado" → Cliente califica (1-5 ⭐)
      ↓
Admin ve todo en el mapa live del panel
```

---

## Estados de solicitud

`pending` → `accepted` → `on_the_way` → `arrived` → `in_progress` → `completed`

También puede cancelarse en cualquier punto: `cancelled`

---

## Levantar en desarrollo

```bash
# 1. Copiar variables de entorno
cp .env.example soscar_backend/.env

# 2. Instalar backend
cd soscar_backend && npm install

# 3. Migrar base de datos (con PostgreSQL corriendo)
npx prisma migrate dev --name init
npx prisma db seed

# 4. Levantar backend
npm run dev

# 5. Levantar admin (otra terminal)
cd ../soscar_admin && npm install && npm run dev

# 6. App Flutter
cd ../soscar_app && flutter pub get && flutter run
```

---

## Docker (todo junto)

```bash
cp .env.example .env
docker-compose up -d
docker-compose exec backend node prisma/seed.js
```

- Backend API: http://localhost:3001
- Panel Admin: http://localhost:5174
- Admin login: admin@soscar.bo / admin123

---

## Estructura del proyecto

```
Sos-Car/
├── soscar_backend/      Node.js API
│   ├── src/routes/      auth, mechanics, clients, requests, tracking, admin
│   └── prisma/          Schema PostgreSQL
├── soscar_app/          Flutter app
│   └── lib/
│       ├── core/        theme (verde), routes, services, constants
│       ├── features/    splash, onboarding, auth, client, mechanic, tracking
│       └── shared/      providers, models, widgets
├── soscar_admin/        React panel
│   └── src/pages/       Dashboard, Mecánicos, Clientes, Solicitudes, MapaLive
└── docker-compose.yml
```
# sos_car
