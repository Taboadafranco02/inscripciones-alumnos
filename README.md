# Inscripción de alumnos a carreras

Aplicación web desarrollada en Perl, HTML, JavaScript y PostgreSQL que permite la inscripción pública de alumnos y la administración privada mediante un ABM.

Proyecto preparado para Windows 10 con XAMPP/Apache y PostgreSQL 17.

## Decisiones técnicas

El enunciado requiere Perl, pero no exige un framework. Por esa razón, la aplicación usa **Perl CGI** y módulos específicos para cada responsabilidad:

- `DBI` y `DBD::Pg` para la conexión y consultas a PostgreSQL.
- `JSON::PP` para intercambiar datos JSON entre el frontend y la API.
- Módulos propios de servicio y repositorio para separar reglas de negocio y acceso a datos.

Se utiliza **XAMPP como entorno local de servidor**, no como framework ni para ejecutar PHP. XAMPP aporta Apache, que en este proyecto se utiliza para:

- Ejecutar los endpoints CGI escritos en Perl.
- Publicar los archivos HTML, CSS y JavaScript.
- Proteger la interfaz y API privadas mediante `.htaccess` y `htpasswd`.


## Funcionalidades

### Parte pública

- Formulario de inscripción.
- Carga dinámica de carreras.
- Ingreso de nombre, email, teléfono y nacionalidad.
- Validación de campos obligatorios.
- Control de alumnos duplicados mediante email.
- Diseño responsive.

### Parte privada

- Listado de alumnos.
- Alta de alumnos.
- Modificación de alumnos.
- Baja de alumnos.
- Asignación de una carrera.
- Protección mediante autenticación básica de Apache y `.htaccess`.

## Tecnologías

- Perl CGI
- DBI y DBD::Pg
- Apache HTTP Server
- PostgreSQL
- HTML5
- CSS3
- JavaScript

## Requisitos

- XAMPP con Apache y Perl CGI habilitado.
- PostgreSQL 17 (o una versión compatible).
- Perl con los módulos `DBI`, `DBD::Pg` y `JSON::PP`.
- Herramientas `psql` y `htpasswd` disponibles en la terminal, o sus ejecutables de PostgreSQL/XAMPP.

## Instalación

> ## Acceso a la administración (área privada)
>
> La aplicación no tiene una pantalla de inicio de sesión propia. La protección la realiza Apache mediante autenticación básica y los archivos `.htaccess` incluidos en el proyecto.
>
> Después de completar los pasos 4 y 5 de esta guía y reiniciar Apache, abrir en el navegador:
>
> ```text
> http://localhost/inscripciones/private/
> ```
>
> El navegador mostrará su cuadro nativo solicitando usuario y contraseña. Ingresar el usuario creado con `htpasswd` (por ejemplo, `admin`) y su contraseña. Si las credenciales son correctas, se mostrará el ABM de alumnos.
>
> La API privada queda protegida con las mismas credenciales. Por ejemplo, al abrir directamente esta URL, Apache también debe solicitar autenticación:
>
> ```text
> http://localhost/cgi-bin/inscripciones/api/private/alumnos.pl
> ```
>
> Si el navegador permite ingresar sin pedir usuario y contraseña, revisar que se hayan copiado los archivos ocultos `frontend/private/.htaccess` y `backend/api/private/.htaccess`, y que Apache permita la directiva `AllowOverride AuthConfig` para ambas rutas.


### 1. Crear la base de datos

Desde una terminal con PostgreSQL disponible, crear la base e importar el esquema:

```powershell
createdb -U postgres inscripciones
psql -U postgres -d inscripciones -f .\database\schema.sql
```

El script crea las tablas `carreras` y `alumnos`, su relación, el índice único de email y tres carreras iniciales.

### 2. Configurar la contraseña de PostgreSQL

La contraseña no se guarda en el repositorio. Definí la variable de entorno que utiliza la aplicación:

```powershell
setx INSCRIPCIONES_DB_PASSWORD "tu_contraseña_de_postgresql"
```

Cerrá y abrí nuevamente XAMPP antes de iniciar Apache para que herede la variable. La conexión usa por defecto la base `inscripciones`, el usuario `postgres`, host `127.0.0.1` y puerto `5432`. Esos valores se encuentran en `backend/lib/Config/Database.pm`.

### 3. Publicar los archivos en XAMPP

Con la instalación estándar de XAMPP, copiar el contenido de estas carpetas sin cambiar sus nombres:

```text
origen                                 destino
frontend/public/                       C:\xampp\htdocs\inscripciones\public\
frontend/private/                      C:\xampp\htdocs\inscripciones\private\
backend/                               C:\xampp\cgi-bin\inscripciones\
```

La estructura de `backend` debe conservarse bajo `cgi-bin/inscripciones`, porque los CGI resuelven los módulos de `backend/lib` mediante `FindBin`.

Las URLs resultantes son:

- Formulario público: `http://localhost/inscripciones/public/`
- Administración: `http://localhost/inscripciones/private/`
- API pública: `http://localhost/cgi-bin/inscripciones/api/public/`
- API privada: `http://localhost/cgi-bin/inscripciones/api/private/`

### 4. Habilitar CGI y `.htaccess` en Apache

Verificá que Apache permita ejecutar archivos `.pl` dentro de `C:/xampp/cgi-bin/` y que acepte directivas de autenticación en `.htaccess`. En la configuración de Apache, las carpetas que contienen la interfaz privada y el CGI privado deben permitir al menos:

```apache
AllowOverride AuthConfig
```

La instalación estándar de XAMPP ya configura `C:/xampp/cgi-bin/` como directorio CGI. Si se utiliza otra ubicación, configurar el `ScriptAlias` o el handler CGI correspondiente.

### 5. Crear el usuario de administración

Los archivos `.htaccess` de la interfaz y de la API privada esperan el archivo de credenciales en:

```text
C:\xampp\apache\conf\.htpasswd-inscripciones
```

Crear el primer usuario con:

```powershell
C:\xampp\apache\bin\htpasswd.exe -c C:\xampp\apache\conf\.htpasswd-inscripciones admin
```

El comando solicitará la contraseña. Para agregar más usuarios, ejecutar el mismo comando sin `-c`. No subir ese archivo al repositorio: ya está excluido por `.gitignore`.

Después de estos pasos, reiniciar Apache desde el panel de XAMPP. Al abrir la administración, Apache solicitará las credenciales. La misma protección se aplica a los endpoints administrativos.

### Ejemplos de acceso con localhost

Con Apache iniciado y las carpetas copiadas en XAMPP, estos son los accesos esperados:

| Qué se quiere hacer | URL para escribir en el navegador | Resultado esperado |
| --- | --- | --- |
| Inscribir un alumno | `http://localhost/inscripciones/public/` | Se muestra el formulario público. No solicita credenciales. |
| Administrar alumnos | `http://localhost/inscripciones/private/` | El navegador solicita usuario y contraseña de Apache. Luego se muestra el ABM. |
| Consultar carreras | `http://localhost/cgi-bin/inscripciones/api/public/carreras.pl` | Se devuelve un JSON con las carreras disponibles. No solicita credenciales. |
| Consultar alumnos por API | `http://localhost/cgi-bin/inscripciones/api/private/alumnos.pl` | El navegador solicita las mismas credenciales antes de devolver el JSON. |

`localhost` significa “esta misma computadora”. Por eso, estas URLs funcionan en el equipo donde están instalados XAMPP, Apache y PostgreSQL.

Si el proyecto se ejecuta en otro equipo de la red, reemplazar `localhost` por la dirección IP o nombre de ese servidor. Por ejemplo:

```text
http://192.168.1.25/inscripciones/private/
```

En ese caso también hay que actualizar las constantes `API_BASE`, `API_PUBLICA` y `API_PRIVADA` de los archivos JavaScript si la API no queda alojada en el mismo servidor web.

### Diagnóstico de acceso al área privada

Si no se puede acceder al ABM, verificar en este orden:

1. Apache debe figurar como iniciado en el panel de XAMPP.
2. Debe existir el archivo `C:\xampp\apache\conf\.htpasswd-inscripciones`.
3. Deben haberse copiado ambos archivos ocultos `.htaccess`. Windows puede no mostrarlos si el Explorador oculta archivos que comienzan con punto.
4. La ruta de `AuthUserFile` en los dos `.htaccess` debe coincidir exactamente con la ruta del archivo `.htpasswd-inscripciones`.
5. Apache debe permitir `AllowOverride AuthConfig` en `C:/xampp/htdocs/inscripciones/private/` y en `C:/xampp/cgi-bin/inscripciones/api/private/`.
6. Luego de modificar Apache, `.htaccess` o las credenciales, reiniciar Apache desde XAMPP.

Si aparece el cuadro de credenciales, pero Apache las rechaza, actualizar la contraseña del usuario existente ejecutando `htpasswd.exe` sin `-c`. La opción `-c` solo se usa para crear el primer archivo de credenciales; usada nuevamente reemplazaría el archivo anterior.

## Prueba manual rápida

1. Abrir el formulario público y comprobar que se carguen las carreras.
2. Crear un alumno con todos los campos completos.
3. Repetir el alta con el mismo email y comprobar que se informe el duplicado.
4. Abrir la administración, autenticarse y comprobar el listado.
5. Crear, modificar y eliminar un alumno desde el ABM.
6. Intentar acceder directamente a `http://localhost/cgi-bin/inscripciones/api/private/alumnos.pl` y verificar que Apache solicite las mismas credenciales.

## Estructura

```text
inscripciones-alumnos/
├── backend/
│   ├── api/
│   │   ├── public/
│   │   └── private/
│   └── lib/
│       ├── Config/
│       ├── Repository/
│       └── Service/
├── frontend/
│   ├── public/
│   └── private/
├── database/
│   └── schema.sql
├── .gitignore
└── README.md
```