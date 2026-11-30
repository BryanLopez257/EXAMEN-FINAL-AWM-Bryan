#!/usr/bin/env bash
# Prepara el proyecto Flutter antes del examen (lo ejecuta el docente una vez,
# o cada estudiante al preparar su equipo). Genera la carpeta android/ sin
# tocar lib/ ni test/, y permite HTTP sin cifrar hacia la API local.
set -euo pipefail
cd "$(dirname "$0")"

flutter create --platforms=android --project-name campustareas_app --org ec.edu.campus .
rm -f test/widget_test.dart   # prueba de ejemplo de la plantilla; no aplica a esta app

MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q usesCleartextTraffic "$MANIFEST"; then
  sed -i.bak 's/<application/<application android:usesCleartextTraffic="true"/' "$MANIFEST"
  rm -f "$MANIFEST.bak"
fi

flutter pub get
flutter analyze || true
