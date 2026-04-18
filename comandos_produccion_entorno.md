# 🚗 SOS Car — Comandos de Producción y Entorno

Guía completa para levantar, configurar y desplegar el proyecto en entornos
de desarrollo y producción.

---

## 📋 Índice

1. [Requisitos previos](#1-requisitos-previos)
2. [Clonar y preparar el proyecto](#2-clonar-y-preparar-el-proyecto)
3. [Variables de entorno](#3-variables-de-entorno)
4. [Entorno de desarrollo (local)](#4-entorno-de-desarrollo-local)
5. [Base de datos — migraciones y seed](#5-base-de-datos--migraciones-y-seed)
6. [App Flutter — Android](#6-app-flutter--android)
7. [Docker — todo junto](#7-docker--todo-junto)
8. [Producción en VPS](#8-producción-en-vps)
9. [Usuarios de prueba](#9-usuarios-de-prueba)
10. [Comandos de mantenimiento](#10-comandos-de-mantenimiento)

---

## 1. Requisitos previos

### Para desarrollo local

| Herramienta    | Versión mínima | Instalación                                |
|----------------|----------------|--------------------------------------------|
| Node.js        | 20 LTS         | https://nodejs.org                         |
| npm            | 10+            | Incluido con Node.js                       |
| PostgreSQL      | 16             | https://www.postgresql.org/download/       |
| Flutter SDK    | 3.22+          | https://docs.flutter.dev/get-started/install |
| Android Studio | Hedgehog+      | Para emulador / compilar APK               |
| Docker         | 24+            | https://www.docker.com/get-started         |
| Docker Compose | v2             | Incluido con Docker Desktop                |

### Verificar instalaciones

```bash
node --version        # v20.x.x
npm --version         # 10.x.x
flutter --version     # Flutter 3.x.x
docker --version      # Docker 24.x.x
docker compose version # Docker Compose version v2.x.x
psql --version        # psql (PostgreSQL) 16.x
```

---

## 2. Clonar y preparar el proyecto

```bash
# Si el proyecto está en un repositorio Git
git clone <URL_DEL_REPO> Sos-Car
cd Sos-Car

# Si ya tienes la carpeta local
cd /home/pilat/Documentos/DESARROLLO_SOFTWARE/Sos-Car
```

### Estructura de carpetas

```
Sos-Car/
├── soscar_backend/       API Node.js
├── soscar_app/           App Flutter
├── soscar_admin/         Panel Admin React
├── docker-compose.yml
├── .env.example
├── comandos_produccion_entorno.md   ← este archivo
└── arquitectura_especificaciones.md
```

---

## 3. Variables de entorno

### Backend (`soscar_backend/.env`)

```bash
# Copiar la plantilla
cp .env.example soscar_backend/.env
```

Editar `soscar_backend/.env`:

```env
# ── Base de datos ─────────────────────────────────────────────────────────────
DATABASE_URL="postgresql://soscar_user:soscar_pass@localhost:5432/soscar_db"

# ── JWT ───────────────────────────────────────────────────────────────────────
JWT_SECRET="cambia_esto_por_una_cadena_aleatoria_de_minimo_32_caracteres"
JWT_EXPIRES_IN="7d"

# ── Servidor ──────────────────────────────────────────────────────────────────
PORT=3001
PUBLIC_URL="http://localhost:3001"    # En producción: https://tudominio.com

# ── Uploads ───────────────────────────────────────────────────────────────────
MAX_FILE_SIZE_MB=5
```

### API en la app Flutter (`soscar_app/lib/core/services/api_service.dart`)

Cambiar la línea de `_baseUrl` según el entorno:

```dart
// Emulador Android (apunta al localhost del PC)
static const String _baseUrl = 'http://10.0.2.2:3001/api';

// Dispositivo físico (IP local de tu PC)
static const String _baseUrl = 'http://192.168.1.X:3001/api';

// Producción
static const String _baseUrl = 'https://tudominio.com/api';
```

---

## 4. Entorno de desarrollo (local)

### 4.1 Backend API

```bash
cd soscar_backend

# Instalar dependencias
npm install

# Generar cliente Prisma
npx prisma generate

# Crear la base de datos y aplicar migraciones (ver sección 5)
npx prisma migrate dev --name init

# Seed (datos iniciales)
node prisma/seed.js

# Iniciar en modo desarrollo (con hot-reload)
npm run dev
```

La API quedará disponible en: `http://localhost:3001`
Health check: `http://localhost:3001/health`

---

### 4.2 Panel Admin React

```bash
cd soscar_admin

# Instalar dependencias
npm install

# Iniciar en modo desarrollo
npm run dev
```

El panel quedará disponible en: `http://localhost:5174`

---

### 4.3 App Flutter

```bash
cd soscar_app

# Obtener dependencias
flutter pub get

# Verificar dispositivos disponibles
flutter devices

# Correr en emulador Android
flutter run

# Correr en dispositivo físico conectado por USB
flutter run -d <DEVICE_ID>

# Correr especificando un dispositivo
flutter run -d emulator-5554
```

---

## 5. Base de datos — migraciones y seed

### Crear la base de datos en PostgreSQL

```bash
# Entrar al cliente PostgreSQL
psql -U postgres

# Crear usuario y base de datos
CREATE USER soscar_user WITH PASSWORD 'soscar_pass';
CREATE DATABASE soscar_db OWNER soscar_user;
GRANT ALL PRIVILEGES ON DATABASE soscar_db TO soscar_user;
\q
```

### Migraciones Prisma

```bash
cd soscar_backend

# Crear y aplicar migración inicial (desarrollo)
npx prisma migrate dev --name init

# Aplicar migraciones en producción (no crea nuevas, solo aplica las existentes)
npx prisma migrate deploy

# Ver estado de migraciones
npx prisma migrate status

# Resetear base de datos (¡BORRA TODOS LOS DATOS! Solo en desarrollo)
npx prisma migrate reset

# Abrir Prisma Studio (interfaz visual de la DB)
npx prisma studio
```

### Seed — Datos iniciales

```bash
cd soscar_backend
node prisma/seed.js
```

Crea:
- Admin: `admin@soscar.bo` / `admin123`
- Cliente de prueba: `cliente@test.bo` / `cliente123`
- Mecánico de prueba (aprobado): `mecanico@test.bo` / `mecanico123`

---

## 6. App Flutter — Android

### Generar APK de debug (para pruebas)

```bash
cd soscar_app
flutter build apk --debug
# Archivo en: build/app/outputs/flutter-apk/app-debug.apk
```

### Generar APK de release (para distribuir)

```bash
# 1. Configurar keystore (solo la primera vez)
keytool -genkey -v -keystore soscar-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias soscar-key

# 2. Crear archivo key.properties en android/
cat > soscar_app/android/key.properties << 'EOF'
storePassword=TU_CONTRASENA
keyPassword=TU_CONTRASENA
keyAlias=soscar-key
storeFile=../soscar-release-key.jks
EOF

# 3. Editar android/app/build.gradle para usar el keystore
# (ver documentación oficial de Flutter para firma de APK)

# 4. Compilar APK release
flutter build apk --release
# Archivo en: build/app/outputs/flutter-apk/app-release.apk

# 5. Compilar App Bundle (para Google Play Store)
flutter build appbundle --release
# Archivo en: build/app/outputs/bundle/release/app-release.aab
```

### Instalar APK en dispositivo conectado

```bash
flutter install
# O con adb directamente:
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### Comandos Flutter útiles

```bash
# Verificar entorno Flutter
flutter doctor

# Limpiar caché y archivos generados
flutter clean

# Actualizar dependencias
flutter pub upgrade

# Ver logs en tiempo real del dispositivo
flutter logs

# Analizar código
flutter analyze

# Formatear código
dart format lib/
```

---

## 7. Docker — todo junto

### Levantar todos los servicios

```bash
cd Sos-Car

# Copiar variables de entorno
cp .env.example soscar_backend/.env
# Editar soscar_backend/.env con tus valores

# Construir y levantar todos los contenedores
docker compose up -d --build

# Ver logs en tiempo real
docker compose logs -f

# Ver logs de un servicio específico
docker compose logs -f backend
docker compose logs -f admin
docker compose logs -f db
```

### Servicios disponibles con Docker

| Servicio     | URL                          |
|--------------|------------------------------|
| API Backend  | http://localhost:3001        |
| Panel Admin  | http://localhost:5174        |
| PostgreSQL   | localhost:5432               |

### Aplicar seed con Docker

```bash
# Ejecutar seed dentro del contenedor del backend
docker compose exec backend node prisma/seed.js
```

### Otros comandos Docker útiles

```bash
# Ver estado de los contenedores
docker compose ps

# Detener todos los servicios
docker compose stop

# Detener y eliminar contenedores (mantiene volúmenes)
docker compose down

# Detener y eliminar TODO incluyendo volúmenes (¡BORRA LOS DATOS!)
docker compose down -v

# Reconstruir solo un servicio
docker compose up -d --build backend

# Entrar al contenedor del backend
docker compose exec backend sh

# Entrar a PostgreSQL dentro del contenedor
docker compose exec db psql -U soscar_user -d soscar_db

# Ver uso de recursos
docker stats
```

---

## 8. Producción en VPS

### 8.1 Preparar el servidor (Ubuntu 22.04 / Debian 12)

```bash
# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
newgrp docker

# Instalar Docker Compose v2
sudo apt install docker-compose-plugin -y

# Instalar Nginx (si no usas Docker para el proxy)
sudo apt install nginx -y

# Instalar Certbot (SSL gratuito con Let's Encrypt)
sudo apt install certbot python3-certbot-nginx -y
```

### 8.2 Subir el proyecto al servidor

```bash
# Opción A: Git clone en el servidor
ssh usuario@TU_IP
git clone <URL_REPO> /opt/soscar
cd /opt/soscar

# Opción B: Copiar desde tu PC con rsync
rsync -avz --exclude='node_modules' --exclude='.dart_tool' \
  Sos-Car/ usuario@TU_IP:/opt/soscar/
```

### 8.3 Configurar variables de producción

```bash
# En el servidor
cd /opt/soscar
cp .env.example soscar_backend/.env
nano soscar_backend/.env
```

Valores para producción:

```env
DATABASE_URL="postgresql://soscar_user:CONTRASENA_SEGURA@db:5432/soscar_db"
JWT_SECRET="cadena_aleatoria_muy_larga_y_segura_minimo_64_caracteres"
JWT_EXPIRES_IN="7d"
PORT=3001
PUBLIC_URL="https://tudominio.com"
MAX_FILE_SIZE_MB=5
```

### 8.4 docker-compose de producción (ajustar puertos)

```bash
# Levantar en producción
docker compose -f docker-compose.yml up -d --build

# Aplicar seed
docker compose exec backend node prisma/seed.js

# Verificar que todo funciona
curl http://localhost:3001/health
```

### 8.5 Configurar Nginx como proxy reverso

```bash
# Crear configuración de Nginx
sudo nano /etc/nginx/sites-available/soscar
```

Contenido:

```nginx
# Panel Admin
server {
    listen 80;
    server_name admin.tudominio.com;

    location / {
        proxy_pass http://localhost:5174;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}

# API Backend
server {
    listen 80;
    server_name api.tudominio.com;

    # Límite de subida para fotos de documentos
    client_max_body_size 10M;

    location / {
        proxy_pass http://localhost:3001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_http_version 1.1;
    }
}
```

```bash
# Activar el sitio
sudo ln -s /etc/nginx/sites-available/soscar /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# Instalar SSL con Let's Encrypt
sudo certbot --nginx -d admin.tudominio.com -d api.tudominio.com
```

### 8.6 Auto-arranque del sistema

```bash
# Los contenedores Docker ya tienen restart: unless-stopped
# Para asegurarse que Docker inicie con el sistema:
sudo systemctl enable docker

# Crear servicio systemd para el proyecto (opcional)
sudo nano /etc/systemd/system/soscar.service
```

```ini
[Unit]
Description=SOS Car Platform
Requires=docker.service
After=docker.service

[Service]
WorkingDirectory=/opt/soscar
ExecStart=/usr/bin/docker compose up
ExecStop=/usr/bin/docker compose down
Restart=always

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl enable soscar
sudo systemctl start soscar
```

---

## 9. Usuarios de prueba

Creados con `node prisma/seed.js`:

| Rol      | Email                  | Contraseña    |
|----------|------------------------|---------------|
| Admin    | admin@soscar.bo        | admin123      |
| Cliente  | cliente@test.bo        | cliente123    |
| Mecánico | mecanico@test.bo       | mecanico123   |

> ⚠️ **Cambiar estas contraseñas antes de ir a producción.**

---

## 10. Comandos de mantenimiento

### Backup de la base de datos

```bash
# Con Docker
docker compose exec db pg_dump -U soscar_user soscar_db > backup_$(date +%Y%m%d).sql

# Sin Docker (PostgreSQL local)
pg_dump -U soscar_user soscar_db > backup_$(date +%Y%m%d).sql
```

### Restaurar backup

```bash
# Con Docker
cat backup_20250411.sql | docker compose exec -T db psql -U soscar_user soscar_db

# Sin Docker
psql -U soscar_user soscar_db < backup_20250411.sql
```

### Ver logs de errores

```bash
# Backend en Docker
docker compose logs backend --tail=100

# Backend local (con pm2 en producción)
pm2 logs soscar-api

# Nginx
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

### Actualizar el proyecto en producción

```bash
cd /opt/soscar

# Descargar cambios
git pull origin main

# Reconstruir e reiniciar
docker compose up -d --build

# Si hay nuevas migraciones de base de datos
docker compose exec backend npx prisma migrate deploy
```

### Reiniciar un servicio específico

```bash
docker compose restart backend
docker compose restart admin
docker compose restart db
```

### Monitorear el sistema

```bash
# Ver uso de CPU/RAM de los contenedores
docker stats

# Ver procesos dentro del contenedor
docker compose exec backend top

# Ver conexiones a la base de datos
docker compose exec db psql -U soscar_user -d soscar_db -c "SELECT * FROM pg_stat_activity;"
```

### Limpiar Docker (liberar espacio)

```bash
# Eliminar imágenes sin usar
docker image prune -f

# Eliminar volúmenes sin usar (¡cuidado, no ejecutar si hay datos!)
docker volume prune -f

# Limpieza general
docker system prune -f
```

---

## 🆘 Solución de problemas frecuentes

### Error: "Port already in use"
```bash
# Ver qué proceso usa el puerto 3001
sudo lsof -i :3001
sudo kill -9 <PID>
```

### Error de conexión entre Flutter y backend
```bash
# Verificar que el backend está corriendo
curl http://localhost:3001/health

# En emulador Android, la IP del PC es 10.0.2.2 (no localhost)
# En dispositivo físico, usar la IP local del PC: 192.168.1.X
```

### Error de Prisma: "Can't reach database server"
```bash
# Verificar que PostgreSQL está corriendo
sudo systemctl status postgresql
# O con Docker:
docker compose ps db
```

### Error de Flutter: "Package not found"
```bash
flutter clean
flutter pub get
flutter run
```

### Reconstruir la app admin después de cambios de configuración Tailwind
```bash
cd soscar_admin
npm run build
```
