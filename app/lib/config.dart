// URL base de la API, sin "/v1" al final.
//
// TODO 5 (resuelto): la URL se lee de una variable de compilación, de modo
// que no queda escrita en el código. Ejecute la app así:
//   flutter run --dart-define=API_URL=http://10.0.2.2:<puerto de su variante>
const String apiUrl = String.fromEnvironment('API_URL');
