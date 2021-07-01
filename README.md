# Sistema de Mesa de Ayuda (Help Desk)

Aplicación web para registrar, asignar, atender y cerrar solicitudes de soporte (tickets). Hecha con **PHP**, **MySQL/MariaDB** y **jQuery**, sobre la plantilla administrativa **StartUI**.

El sistema tiene dos perfiles:

- **Usuario**: crea tickets, conversa con soporte en cada ticket, adjunta archivos y califica la atención.
- **Soporte**: ve todos los tickets, los asigna, responde, los cierra y administra los catálogos y los usuarios.

---

## Funcionalidades

**Acceso**
- Login con correo y contraseña, con pantallas separadas para Usuario y Soporte.
- Inicio de sesión con Google (Google Identity Services).
- Recuperación de contraseña por correo.
- Cambio de contraseña desde el perfil.

**Tickets**
- Crear tickets con título, categoría, subcategoría, prioridad, descripción con texto enriquecido (Summernote) y varios adjuntos.
- Consultar tickets: el usuario ve los suyos y soporte ve todos.
- Filtrar por título, categoría y prioridad.
- Detalle del ticket con historial de comentarios (línea de tiempo) y adjuntos en cada comentario.
- Asignar un ticket a un agente de soporte.
- Cerrar y reabrir tickets. Ambas acciones quedan registradas en el historial.
- Encuesta de satisfacción (estrellas y comentario) al cerrar un ticket.
- Respuesta sugerida por IA (OpenAI) a partir de la descripción del ticket.

**Notificaciones**
- Notificación dentro del sistema al asignar un ticket, con alerta en la cabecera y listado en *Notificaciones*.
- Correo al abrir, asignar, comentar y cerrar un ticket, y para recuperar la contraseña.
- WhatsApp (Twilio) al abrir, asignar y cerrar un ticket.

**Dashboard**
- Totales de tickets (todos, abiertos y cerrados) y gráfico por categoría (Morris.js).
- Calendario de tickets por fecha de creación (FullCalendar): verde si está abierto, rojo si está cerrado.

**Mantenimientos (solo Soporte)**
- Usuarios, categorías, subcategorías y prioridades (crear, editar y eliminar).

---

## Tecnologías

| Capa | Herramienta |
|---|---|
| Backend | PHP 7.2.5+ / 8.x, PDO |
| Base de datos | MySQL / MariaDB (procedimientos almacenados) |
| Frontend | HTML5, jQuery, Bootstrap 4 (plantilla StartUI) |
| Librerías UI | DataTables, SweetAlert, Summernote, Select2, Morris.js, FullCalendar, Star Rating |
| Dependencias PHP (Composer) | `phpmailer/phpmailer` ^6.8, `vlucas/phpdotenv` ^5.6 |
| Servicios externos | SMTP, Google Identity Services, OpenAI API, Twilio WhatsApp API |

---

## Requisitos

- Servidor local con Apache, PHP y MySQL/MariaDB: **XAMPP**, **WAMP** o **Laragon**.
- **PHP 7.2.5 o superior**, con las extensiones `pdo_mysql`, `openssl`, `curl` y `mbstring`.
- **Composer**.
- **Git** (opcional).

---

## Instalación

1. **Clonar el proyecto** en la carpeta pública del servidor (`htdocs` en XAMPP, `www` en WAMP):

   ```bash
   git clone https://github.com/ZielGit/HelpDesk.git
   cd HelpDesk
   ```

2. **Instalar las dependencias**:

   ```bash
   composer install
   ```

3. **Crear la base de datos** e importar el respaldo `backup/help_desk.sql`, que trae la estructura completa (tablas y procedimientos almacenados) y [datos de prueba](#datos-de-prueba-y-credenciales-demo):

   ```bash
   mysql -u root -p -e "CREATE DATABASE help_desk CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
   mysql -u root -p help_desk < backup/help_desk.sql
   ```

   En phpMyAdmin: cree la base `help_desk`, selecciónela y use **Importar** con `backup/help_desk.sql`.

   > El respaldo **borra y vuelve a crear** las tablas (`DROP TABLE IF EXISTS`). No lo importe sobre una base con datos que quiera conservar.

4. **Configurar el entorno**: copie `.env.example` a `.env` y ajuste los valores (vea [Configuración](#configuración-env)).

   ```bash
   cp .env.example .env
   ```

5. **Permitir la escritura de adjuntos**: Apache debe poder crear las carpetas `public/document/` y `public/document_detalle/`. Se crean solas al subir el primer archivo.

6. **Abrir el sistema** en `APP_URL`, por ejemplo `http://localhost/HelpDesk`:
   - Acceso de usuarios: `/index.php`
   - Acceso de soporte: `/view/accesosoporte/`

   Entre con las [credenciales demo](#datos-de-prueba-y-credenciales-demo). Para crear sus propios usuarios, entre con una cuenta de soporte y use **Mantenimiento → Usuarios**.

---

## Datos de prueba y credenciales demo

El respaldo `backup/help_desk.sql` carga datos de ejemplo para no empezar con el sistema vacío.

**Credenciales demo** (contraseña `123456`):

| Perfil | Correo | Contraseña | Acceso |
|---|---|---|---|
| Usuario | `usuario.demo@example.com` | `123456` | `/index.php` |
| Soporte | `soporte.demo@example.com` | `123456` | `/view/accesosoporte/` |

Los demás usuarios del respaldo (agentes de soporte y empleados de distintas áreas) también usan la contraseña `123456`.

**Contenido:**

| Datos | Detalle |
|---|---|
| Usuarios | 17: 2 cuentas demo, 4 agentes de soporte, 10 usuarios de distintas áreas y 1 usuario eliminado |
| Catálogos | 5 categorías, 19 subcategorías y 4 prioridades (Bajo, Medio, Alto, Crítico). Incluye registros eliminados para probar los filtros |
| Tickets | 35: 22 cerrados (con o sin encuesta), 8 abiertos y asignados, 5 abiertos sin asignar. Uno fue reabierto y vuelto a cerrar |
| Historial | Conversaciones entre usuario y soporte, con las líneas de cierre y reapertura |
| Adjuntos | 4 en tickets y 3 en comentarios |
| Notificaciones | Asignaciones de tickets. Cada agente tiene una pendiente, que aparece como alerta al entrar |

Las cuentas demo tienen tickets en todos los estados, así que todas las vistas muestran información.

> Los correos `@example.com` y los teléfonos `+51900000xxx` son ficticios, para que las notificaciones de prueba no lleguen a personas reales.
>
> Los registros de adjuntos apuntan a `public/document/` y `public/document_detalle/`. Esas carpetas están en `.gitignore`, así que en una instalación nueva los archivos no existen y los enlaces darán error 404.

---

## Configuración (.env)

| Variable | Descripción |
|---|---|
| `APP_URL` | URL base del sistema, sin `/` al final. Se usa en las redirecciones. Ej.: `http://localhost/HelpDesk` |
| `DB_HOST` / `DB_DATABASE` / `DB_USERNAME` / `DB_PASSWORD` | Conexión a MySQL |
| `MAIL_HOST` / `MAIL_PORT` / `MAIL_USERNAME` / `MAIL_PASSWORD` / `MAIL_ENCRYPTION` | Servidor SMTP. `MAIL_ENCRYPTION` puede ser `tls` o `ssl` |
| `MAIL_FROM_ADDRESS` / `MAIL_FROM_NAME` | Remitente de los correos |
| `OPENAI_API_URL` / `OPENAI_API_KEY` | Respuesta sugerida por IA |
| `TWILIO_ACCOUNT_SID` / `TWILIO_AUTH_TOKEN` | Envío de WhatsApp |

`.env` está en `.gitignore`. **Nunca suba credenciales al repositorio.**

Para probar los correos en local puede usar Mailtrap (los valores por defecto `127.0.0.1:2525` apuntan a un servidor SMTP local).

---

## Estructura del proyecto

El proyecto sigue un patrón MVC sencillo. Cada vista llama por AJAX a `controller/<modulo>.php?op=<accion>`, y el controller usa los modelos.

```
HelpDesk/
├── index.php              # Login de usuarios
├── datos.js               # Login con Google
├── config/
│   ├── conexion.php       # Clase Conectar (PDO, sesión, carga de .env)
│   └── mailer.php         # Envío de correos con plantillas (PHPMailer)
├── controller/            # Endpoints AJAX (switch por ?op=)
│   ├── ticket.php         # Crear, listar, detalle, asignar, cerrar, reabrir, encuesta, dashboard
│   ├── usuario.php        # CRUD de usuarios, totales, login con Google
│   ├── categoria.php / subcategoria.php / prioridad.php
│   ├── documento.php      # Adjuntos del ticket
│   ├── notificacion.php   # Notificaciones internas
│   ├── email.php / whatsapp.php / chatgpt.php
├── models/                # Acceso a datos e integraciones
├── view/
│   ├── Home/              # Dashboard y calendario
│   ├── NuevoTicket/       # Formulario de ticket
│   ├── ConsultarTicket/   # Listado, filtro y asignación
│   ├── DetalleTicket/     # Conversación, adjuntos, cierre, IA
│   ├── Encuesta/          # Encuesta de satisfacción
│   ├── MntUsuario/ MntCategoria/ MntSubCategoria/ MntPrioridad/
│   ├── MntNotificacion/   # Listado de notificaciones
│   ├── MntPerfil/         # Cambio de contraseña
│   ├── accesosoporte/     # Login de soporte
│   ├── ResetPassword/     # Recuperar contraseña
│   ├── email/             # Plantillas HTML de los correos
│   └── MainHead/ MainHeader/ MainNav/ MainJs/ Logout/   # Partes comunes del layout
├── public/
│   ├── startui/           # Plantilla StartUI (CSS/JS/librerías de terceros)
│   ├── js/                # Recursos propios (idioma de Summernote)
│   ├── document/          # Adjuntos de tickets (se crea al subir, ignorada por git)
│   └── document_detalle/  # Adjuntos de comentarios (se crea al subir, ignorada por git)
├── backup/
│   └── help_desk.sql      # Estructura de la BD + datos de prueba
├── docs/                  # Mockups y reporte Power BI
└── LICENSE.md             # Licencia MIT
```

---

## Base de datos

| Tabla | Descripción |
|---|---|
| `tm_usuario` | Usuarios. `rol_id`: 1 = Usuario, 2 = Soporte. `est`: 1 = activo, 0 = eliminado |
| `tm_ticket` | Tickets: estado (`Abierto`/`Cerrado`), asignado (`usu_asig`), fechas de creación, asignación y cierre, encuesta (`tick_estre`, `tick_coment`) |
| `td_ticketdetalle` | Comentarios o historial de cada ticket |
| `tm_categoria` / `tm_subcategoria` / `tm_prioridad` | Catálogos |
| `td_documento` | Adjuntos al crear el ticket |
| `td_documento_detalle` | Adjuntos de los comentarios |
| `tm_notificacion` | Notificaciones internas. `est`: 2 = nueva, 1 = mostrada, 0 = leída |

Procedimientos almacenados principales: `filtrar_ticket`, `sp_i_ticketdetalle_01` (comentario de cierre), `sp_l_usuario_01/02`, `sp_d_usuario_01` y `sp_l_reporte_01`.

---

## Roles y módulos

| Módulo | Usuario (1) | Soporte (2) |
|---|:---:|:---:|
| Inicio (dashboard) | Sus tickets | Todos los tickets |
| Nuevo ticket | ✔ | ✔ |
| Consultar ticket | Sus tickets | Todos, con filtros y asignación |
| Detalle / comentar / cerrar | ✔ | ✔ |
| Encuesta de satisfacción | ✔ | — |
| Mantenimiento de usuarios, categorías, subcategorías y prioridades | — | ✔ |
| Notificaciones y perfil | ✔ | ✔ |

---

## Flujo de un ticket

```
Usuario crea el ticket ──► Abierto (correo + WhatsApp al usuario)
        │
        ▼
Soporte asigna un agente ──► notificación interna + correo + WhatsApp
        │
        ▼
Usuario y soporte comentan (con adjuntos) ──► correo por cada comentario
        │
        ▼
Se cierra el ticket ──► Cerrado (correo al usuario y al agente, con enlace a la encuesta)
        │
        ├──► El usuario responde la encuesta (1 a 5 estrellas y comentario)
        └──► Se puede reabrir desde el listado ──► vuelve a Abierto
```

---

## Integraciones

- **Correo (PHPMailer):** las plantillas están en `view/email/` y se envían con `Mailer::sendWithTemplate()`.
- **Google Sign-In:** el Client ID está en `index.php` (`g_id_onload`). Para su entorno, cree uno propio en Google Cloud Console y agregue su `APP_URL` a los orígenes autorizados.
- **OpenAI:** se usa en *Detalle de ticket* para sugerir una respuesta. Envía la descripción del ticket a la API.
- **Twilio WhatsApp:** usa el número del sandbox de Twilio. Cada usuario necesita su teléfono registrado (`usu_telf`) con prefijo internacional, por ejemplo `+51...`.

---

## Documentación adicional

En `docs/`:

- `HelpDesk-Mockups.pdf` / `.bmpr`: mockups de las pantallas (Balsamiq).
- `Reporte.pbix`: reporte en Power BI.

---

## Licencia

Este proyecto se distribuye bajo la Licencia MIT. Vea el archivo [LICENSE.md](LICENSE.md) para más detalles.

La plantilla **StartUI** y las librerías de `public/startui/` son de terceros y conservan sus propias licencias.

## Autor

**Frans J. Vilcahuamán Rojas**
- GitHub: [@ZielGit](https://github.com/ZielGit)
- LinkedIn: [in/frans-vilcahuaman](https://www.linkedin.com/in/frans-vilcahuaman/)
