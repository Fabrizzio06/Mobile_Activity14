# Mobile_Activity14 – TareasApp

App SwiftUI (MVVM) con login JWT y CRUD de tareas, conectada por HTTPS (Nginx) al API dockerizado en la VM `10.14.255.75`.

## Estructura

```
TareasApp/                  Proyecto de Xcode
  TareasApp.xcodeproj
  TareasApp/
    Model/       Tarea, APIError (mensajes para el usuario)
    Service/     TareaService (todas las peticiones HTTPS), APIModels (JSON),
                 PinnedSessionDelegate (certificate pinning)
    Resources/   ca.cer (certificado PÚBLICO de la CA local, formato DER)
    ViewModel/   TareaViewModel (toda la lógica: login, CRUD, validaciones, errores)
    Views/       ContentView, LoginView, TareaListView, TareaFormView (solo UI)
api/                        API de Node (Actividad 10 + CRUD de tareas)
  app.js, Dockerfile, .env.example, tareas.sql
```

## API

| Método | Ruta            | Protegida      | Descripción          |
|--------|-----------------|----------------|----------------------|
| POST   | /login          | no             | Regresa el token JWT |
| GET    | /tareas         | verificarToken | Lista las tareas     |
| POST   | /tareas         | verificarToken | Crea una tarea       |
| PUT    | /tareas/:id     | verificarToken | Actualiza una tarea  |
| DELETE | /tareas/:id     | verificarToken | Elimina una tarea    |

Todas las consultas usan parámetros (`$1`, `$2`...), por ejemplo
`pool.query('DELETE FROM tareas WHERE id = $1', [id])`. Nunca se concatena SQL.

### Desplegar en la VM

```bash
cd ~/web_api
docker exec -i postgres-db psql -U admin -d biblioteca < tareas.sql   # solo la primera vez
docker build -t node-app .
docker stop node-server && docker rm node-server
docker run -d --name node-server --network app-network --env-file .env node-app
docker restart nginx-proxy
```

## Correr la app en el simulador

1. Conectarse a la red del campus o a la VPN.
2. Copiar la CA a la Mac: `scp admin01@10.14.255.75:certs/ca.crt ~/certs/ca.crt`
3. Con el simulador abierto: `xcrun simctl keychain booted add-root-cert ~/certs/ca.crt`
4. Abrir `TareasApp/TareasApp.xcodeproj` y correr.
5. Iniciar sesión con un usuario registrado con `POST /registro` (Actividad 10).

> Nunca se copian `ca.key` ni `server.key` al proyecto.

## Certificate pinning (bonus)

`PinnedSessionDelegate` valida el certificado del servidor usando **solo** `ca.cer` como raíz de
confianza (`SecTrustSetAnchorCertificatesOnly`). Si el certificado no fue firmado por nuestra CA
(por ejemplo, un proxy MITM), la conexión se cancela y el usuario ve
"Conexión rechazada: el certificado del servidor no fue firmado por nuestra CA."

`ca.cer` se generó con `openssl x509 -in ca.crt -outform der -out ca.cer`.

**Demo:** cambia temporalmente `baseURL` en `TareaService` a `https://www.apple.com` e intenta iniciar
sesión: el certificado de Apple es válido para el sistema, pero no es de nuestra CA, así que la app lo rechaza.

## Mensajes de error que ve el usuario

- "El título es obligatorio." (guardar con el título vacío)
- "Email o contraseña incorrectos." (login con contraseña mala)
- "Tu sesión expiró, inicia sesión de nuevo." (token vencido, 15 min → regresa al login)
- "No se pudo conectar con el servidor. Revisa tu conexión (red del campus o VPN)."
- "Conexión rechazada: el certificado del servidor no fue firmado por nuestra CA." (pinning)
- "La tarea no existe" y demás mensajes que manda el API.
