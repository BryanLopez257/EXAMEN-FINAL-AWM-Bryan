# CampusTareas · Examen práctico Flutter y Docker

- **Estudiante:** Bryan López
- **Variante:** puerto **8080** · cambio visual en `TareaTile`: **tareas vencidas en rojo** (fecha de entrega anterior a hoy y no completada → ícono y fecha en rojo con la marca "(vencida)").

Diseño de la app: Material 3 con tema claro/oscuro, resumen (total, pendientes, vencidas),
tarjetas con fecha relativa ("En 4 días"), deslizar para recargar, indicador de conexión con la API
y formulario con campos rellenos y selector de fecha.

## Estructura

```
├── compose.yaml          servicios db (postgres:17-alpine) y api (build ./api)
├── api/                  API Node.js + Dockerfile + .dockerignore
├── db/init/01-datos.sql  tabla y tres tareas de ejemplo (solo con volumen vacío)
├── app/                  app Flutter (TODO 1 a 6 resueltos)
└── evidencias/           salidas de comandos y capturas
```

## 1. Levantar el backend

Requisitos: Docker Desktop en ejecución. Desde la raíz del repositorio:

```bash
docker compose up -d --build
```

- `db` usa el volumen con nombre `datos_lopez` y ejecuta `db/init/` la primera vez.
- `api` arranca solo cuando `db` está sana (`pg_isready`) y se conecta con
  `DATABASE_URL=postgres://app:secret@db:5432/campus` (resolución por nombre del servicio).
- La API queda publicada en `http://localhost:8080` (dentro del contenedor escucha en 3000).

Comprobación:

```bash
docker compose ps
curl -s http://localhost:8080/v1/tareas
```

## 2. Ejecutar la app

La primera vez, generar la carpeta `android/` y descargar dependencias:

```bash
cd app
bash preparar.sh        # o: flutter create --platforms=android . && flutter pub get
flutter test            # 8 pruebas de los TODO 1 a 4
```

Con el emulador de Android abierto (10.0.2.2 es el computador visto desde el emulador):

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:8080
```

Con un teléfono físico, reemplazar `10.0.2.2` por la IP del computador en la red local.
La URL no está escrita en el código: `lib/config.dart` la lee con `String.fromEnvironment('API_URL')`.

## 3. Persistencia

Comprobada creando una tarea con `curl -X POST`, ejecutando `docker compose down` y
`docker compose up -d`, y verificando con `curl` que la tarea seguía en la lista
(ver `evidencias/parte1.txt`). Los datos viven en el volumen `datos_lopez`; solo
`docker compose down -v` los borra.

## Evidencias

| Archivo | Contenido |
| --- | --- |
| `evidencias/parte1.txt` | `docker compose ps`, lista inicial, POST, down/up y lista tras reiniciar |
| `evidencias/parte2-flutter-test.txt` | salida de `flutter test` (8 pruebas aprobadas) |
| `evidencias/parte3.txt` | lista de la API con la tarea creada desde la app |
| `evidencias/*.png` | capturas de la lista, del formulario y del estado de error |
