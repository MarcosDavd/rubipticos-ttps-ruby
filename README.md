# Rubipticos 
## Trabajo integrador final de la TTPS opcion ruby
| # | Issue | Persona |
|---|---|---|
| 1 | Estructura de la base de datos y setup | Julian |
| 2 | Layout base y «Cómo se juega» | David |
| 3 | Jugador: cookie y nombre | David |
| 4 | Gestión de usuarios del backend (Admin y Editor de puntajes) | Joaquina |
| 5 | Catálogo de crípticos: validación y admin | Joaquina |
| 6 | Puntos de cada críptico y configuración | Julian |
| 7 | Sistema de puntaje y racha | Julian |
| 8 | Partida (con pistas y compartir resultado) | Adrian |
| 9 | Críptico del día | Adrian |
| 10 | Sincronización y seeds | Lauti |
| 11 | Tabla de posiciones | David |
| 12 | Admin de jugadores | David |
| 13 | Módulo de estadísticas | Lauti |
La issue de chatbot queda libre, queda asignada dependiendo de como vaya el proyecto
## Como levantar el proyecto
``` bash
cd rubipticos-ttps-ruby
```
``` bash
yarn install
```
``` bash
bin/setup
```
Instala las gemas de Ruby y las dependencias de JavaScript, prepara la base de datos y arranca la aplicación.
El proyecto queda en http://localhost:3000

En desarrollo, `db:setup` sincroniza el catálogo desde la API oficial. Se necesita conexión a internet; si la API no está disponible o devuelve un catálogo inválido, el seed informa el error y no inventa crípticos locales.
Los seeds de demostración de estadísticas y tabla de posiciones son opcionales y usan IDs del catálogo sincronizado. Se pueden cargar con:

```bash
bin/rails runner "StatsDemoSeedProvisioner.call; LeaderboardDemoSeedProvisioner.call"
```

## Comandos utiles de git
```bash
 - git branch nombre-rama //crea una nueva rama
 - git switch rama-destino //me cambio a rama-destino
 - git checkout -b nueva-rama // crea nueva-rama en base a la rama actual
 - git fetch // trae los ultimos cambios a la rama actual sin cambiar codigo
 - git pull //lo mismo que fetch pero si cambia el codigo
 - git add . //agrega todos los cambios al staging area, el  "." indica todo del directorio actual
 - git commit -m "un comentario" // agrega un comentario a lo que pusimos en el staging area
 - git push // sube todos los cambios al repo remoto
 - git merge nombre-rama // hace un merge trayendo todo lo de nombre-rama a la rama actual
```
## Convenciones de commit
```bash
 - git commit -m "feat: agrego POST de registro de usuario"
 - git commit -m "fix: arregle el controller"
 - git commit -m "docs: actualice el README"
 - git commit -m "style: cambie de estilo la pagina"
 - git commit -m "refactor: refactorice las peticiones htpp de usuarios"
 - git commit -m "chore: cree el .gitignore o actualice la version de un dependencia"
```
## Administrador de prueba (solo desarrollo local)

Configura estas variables en tu archivo local `.env`:

ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=contraseña

En una base local nueva, ejecuta bin/rails db:setup para crear el administrador. Para una base existente sin ese usuario, ejecuta bin/rails admin:create.

## Gestión de usuarios

- Inicio de sesión: `/session/new`
- Listado de usuarios: `/admin/users` (solo administradores)
- Alta de usuario: `/admin/users/new` (solo administradores)
- Edición: `/admin/users/:id/edit` (solo administradores).
- Desactivación lógica: `PATCH /admin/users/:id/deactivate` (solo administradores).
- Catálogo de crípticos: `/admin/cryptics` (solo administradores; búsqueda, filtros y activar/desactivar).
- Sincronización del catálogo: `/admin/synchronizations` (solo administradores)
- Estadisticas `/admin/stats` (solo administradores) 

## Decisiones de diseño 
### sesiones de usuarios y jugadores

La aplicación cuenta con dos tipos de participantes: usuarios para gestion del sistema(admin o editor) y jugadores.

Los administradores y editores utilizan una sesión asociada a su cuenta, ingresan mediante correo y contraseña. Gestionan usuario y jugadores ademas de las configuraciones del sistema.

Los jugadores no necesitan iniciar sesión con usuario y contraseña. Al elegir un nombre, la aplicación lo registra y conserva sus partidas y estadísticas.

Se decidió mantener separados ambos mecanismos porque representan necesidades distintas:

* La sesión de usuario proporciona autenticación y autorización para funciones administrativas.
* El jugador no necesita un mecanismo de acceso de sesiones para utilizar el sistema por lo que se usan cookies para gestionar a los mismos.


  ### Gestión de usurio

- Las cuentas se desactivan en lugar de eliminarse, para conservar su información. Un administrador puede volver a activarlas.
- Para evitar perder el acceso administrativo al sistema, no se permite desactivar la propia cuenta ni desactivar al último administrador activo.
- Los correos se normalizan —se eliminan espacios y se convierten a minúsculas— y deben ser únicos. Las contraseñas deben tener al menos 6 caracteres.

### Validación de crípticos

- Las reglas de validación se aplican en el modelo, de modo que se comprueban al guardar un críptico, independientemente de cómo se haya ingresado.
- La enumeración debe coincidir con la cantidad de letras de la respuesta, y los fragmentos declarados deben aparecer en el enunciado.
- Cada tipo de críptico tiene reglas propias: por ejemplo, la doble definición requiere dos definiciones; el anagrama debe formar la respuesta con las letras del material; y los crípticos ocultos, de iniciales y de finales deben cumplir sus respectivas reglas.

### Sincronización de Crípticos

- Módulo solo disponible para administradores.
- Al levantar la aplicación y realizar en consola `bin/rails db:seed` el seed hecho para los cripticos llama a la función de sincronizar cripticos asociada a la API de la cátedra. 
-  La URL para sincronizar se puede cambiar pero por defecto esta la de la cátedra.
- Al sincronizar se válida que la versión que viene de la API sea la que está vigente de `/v1/version.json`. 
- Si la versión es vigente luego se validan los cripticos uno por uno para que cumplan las validaciones especificadas anteriormente.
- Los crípticos antiguos se desactivan.
- Los que siguen apareciendo se actualizan.
- Si no existen se crean.

### Estadísticas

- Módulo solo disponible para administradores.
- Se realizaron tres gráficos a modo de estadistica.
- Todos los gráficos tienen filtro de fecha desde hasta.
- El útlimo gráfico posee un filtro por Jugador.
- Gráfico consultar cuantas jugadores se registraron, los tres crípticos más jugados y porcentaje de los crípticos resueltos de un jugador de todos los crípticos activos.

## Tecnologias usadas
`ruby 3.3.5`
`Rails 8.1.4`
`Nodejs v22.23.1`
`yarn 1.22.22`
`sqlite 3.51.2`
