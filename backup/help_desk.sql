-- phpMyAdmin SQL Dump
-- version 5.0.2
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 14-06-2021 a las 03:14:01
-- Versión del servidor: 10.4.14-MariaDB
-- Versión de PHP: 7.4.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `help_desk`
--

DELIMITER $$
--
-- Procedimientos
--
DROP PROCEDURE IF EXISTS `filtrar_ticket`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `filtrar_ticket` (IN `tick_titulo` VARCHAR(50), IN `cat_id` INT, IN `prio_id` INT)   BEGIN
    IF tick_titulo = '' THEN
        SET tick_titulo = NULL;
    END IF;

    IF cat_id = '' THEN
        SET cat_id = NULL;
    END IF;

    IF prio_id = '' THEN
        SET prio_id = NULL;
    END IF;

    SELECT
        tm_ticket.tick_id,
        tm_ticket.usu_id,
        tm_ticket.cat_id,
        tm_ticket.tick_titulo,
        tm_ticket.tick_descrip,
        tm_ticket.tick_estado,
        tm_ticket.fech_crea,
        tm_ticket.fech_cierre,
        tm_ticket.usu_asig,
        tm_ticket.fech_asig,
        tm_usuario.usu_nom,
        tm_usuario.usu_ape,
        tm_categoria.cat_nom,
        tm_ticket.prio_id,
        tm_prioridad.prio_nom
    FROM tm_ticket
        INNER JOIN tm_categoria ON tm_ticket.cat_id = tm_categoria.cat_id
        INNER JOIN tm_usuario ON tm_ticket.usu_id = tm_usuario.usu_id
        INNER JOIN tm_prioridad ON tm_ticket.prio_id = tm_prioridad.prio_id
    WHERE tm_ticket.est = 1
        AND tm_ticket.tick_titulo LIKE IFNULL(tick_titulo, tm_ticket.tick_titulo)
        AND tm_ticket.cat_id = IFNULL(cat_id, tm_ticket.cat_id)
        AND tm_ticket.prio_id = IFNULL(prio_id, tm_ticket.prio_id)
    ORDER BY tm_ticket.tick_id DESC;
END$$

DROP PROCEDURE IF EXISTS `filtrar_ticket2`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `filtrar_ticket2` (IN `tick_titulo` VARCHAR(50), IN `cat_id` INT, IN `prio_id` INT)   BEGIN
    SELECT
        tm_ticket.tick_id,
        tm_ticket.usu_id,
        tm_ticket.cat_id,
        tm_ticket.tick_titulo,
        tm_ticket.tick_descrip,
        tm_ticket.tick_estado,
        tm_ticket.fech_crea,
        tm_ticket.fech_cierre,
        tm_ticket.usu_asig,
        tm_ticket.fech_asig,
        tm_usuario.usu_nom,
        tm_usuario.usu_ape,
        tm_categoria.cat_nom,
        tm_ticket.prio_id,
        tm_prioridad.prio_nom
    FROM tm_ticket
        INNER JOIN tm_categoria ON tm_ticket.cat_id = tm_categoria.cat_id
        INNER JOIN tm_usuario ON tm_ticket.usu_id = tm_usuario.usu_id
        INNER JOIN tm_prioridad ON tm_ticket.prio_id = tm_prioridad.prio_id
    WHERE tm_ticket.est = 1
        AND tm_ticket.tick_titulo LIKE IFNULL(tick_titulo, tm_ticket.tick_titulo)
        AND tm_ticket.cat_id LIKE IFNULL(cat_id, tm_ticket.cat_id)
        AND tm_ticket.prio_id LIKE IFNULL(prio_id, tm_ticket.prio_id);
END$$

DROP PROCEDURE IF EXISTS `sp_d_usuario_01`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_d_usuario_01` (IN `xusu_id` INT)   BEGIN
    UPDATE tm_usuario
    SET est = '0',
        fech_elim = NOW()
    WHERE usu_id = xusu_id;
END$$

DROP PROCEDURE IF EXISTS `sp_i_ticketdetalle_01`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_i_ticketdetalle_01` (IN `xtick_id` INT, IN `xusu_id` INT)   BEGIN
    INSERT INTO td_ticketdetalle
        (tickd_id, tick_id, usu_id, tickd_descrip, fech_crea, est)
    VALUES
        (NULL, xtick_id, xusu_id, 'Ticket Cerrado...', NOW(), '1');
END$$

DROP PROCEDURE IF EXISTS `sp_l_reporte_01`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_l_reporte_01` ()   BEGIN
    SELECT
        tick.tick_id AS id,
        tick.tick_titulo AS titulo,
        tick.tick_descrip AS descripcion,
        tick.tick_estado AS estado,
        tick.fech_crea AS FechaCreacion,
        tick.fech_cierre AS FechaCierre,
        tick.fech_asig AS FechaAsignacion,
        CONCAT(usucrea.usu_nom, ' ', usucrea.usu_ape) AS NombreUsuario,
        IFNULL(CONCAT(usuasig.usu_nom, ' ', usuasig.usu_ape), 'SinAsignar') AS NombreSoporte,
        cat.cat_nom AS Categoria,
        prio.prio_nom AS Prioridad,
        sub.cats_nom AS SubCategoria
    FROM tm_ticket tick
        INNER JOIN tm_categoria cat ON tick.cat_id = cat.cat_id
        INNER JOIN tm_subcategoria sub ON tick.cats_id = sub.cats_id
        INNER JOIN tm_usuario usucrea ON tick.usu_id = usucrea.usu_id
        LEFT JOIN tm_usuario usuasig ON tick.usu_asig = usuasig.usu_id
        INNER JOIN tm_prioridad prio ON tick.prio_id = prio.prio_id
    WHERE tick.est = 1;
END$$

DROP PROCEDURE IF EXISTS `sp_l_usuario_01`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_l_usuario_01` ()   BEGIN
    SELECT * FROM tm_usuario WHERE est = '1';
END$$

DROP PROCEDURE IF EXISTS `sp_l_usuario_02`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_l_usuario_02` (IN `xusu_id` INT)   BEGIN
    SELECT * FROM tm_usuario WHERE usu_id = xusu_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `td_documento`
--

DROP TABLE IF EXISTS `td_documento`;
CREATE TABLE IF NOT EXISTS `td_documento` (
  `doc_id` int NOT NULL AUTO_INCREMENT,
  `tick_id` int NOT NULL,
  `doc_nom` varchar(400) COLLATE utf8mb3_spanish_ci NOT NULL,
  `fech_crea` datetime NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`doc_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `td_documento`
--

INSERT INTO `td_documento` (`doc_id`, `tick_id`, `doc_nom`, `fech_crea`, `est`) VALUES
(1, 1, 'log_error_erp.txt', '2021-04-12 09:16:00', 1),
(2, 17, 'requerimiento_laptop_gerente.txt', '2021-05-07 09:01:00', 1),
(3, 25, 'asientos_diferencia_tc.csv', '2021-05-31 16:11:00', 1),
(4, 35, 'rebote_correo.txt', '2021-06-11 08:16:00', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `td_documento_detalle`
--

DROP TABLE IF EXISTS `td_documento_detalle`;
CREATE TABLE IF NOT EXISTS `td_documento_detalle` (
  `det_id` int NOT NULL AUTO_INCREMENT,
  `tickd_id` int NOT NULL,
  `det_nom` varchar(200) COLLATE utf8mb3_spanish_ci NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`det_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `td_documento_detalle`
--

INSERT INTO `td_documento_detalle` (`det_id`, `tickd_id`, `det_nom`, `est`) VALUES
(1, 44, 'guia_outlook_movil.txt', 1),
(2, 77, 'informe_ups_almacen.txt', 1),
(3, 88, 'eventos_sistema_pc_despacho.txt', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `td_ticketdetalle`
--

DROP TABLE IF EXISTS `td_ticketdetalle`;
CREATE TABLE IF NOT EXISTS `td_ticketdetalle` (
  `tickd_id` int NOT NULL AUTO_INCREMENT,
  `tick_id` int NOT NULL,
  `usu_id` int NOT NULL,
  `tickd_descrip` mediumtext COLLATE utf8mb3_spanish_ci NOT NULL,
  `fech_crea` datetime NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`tickd_id`)
) ENGINE=InnoDB AUTO_INCREMENT=93 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `td_ticketdetalle`
--

INSERT INTO `td_ticketdetalle` (`tickd_id`, `tick_id`, `usu_id`, `tickd_descrip`, `fech_crea`, `est`) VALUES
(1, 1, 3, '<p>Buenos días María, estamos revisando el servidor del ERP. ¿Podría indicarnos el rango de fechas y la empresa que está consultando?</p>', '2021-04-12 09:55:00', 1),
(2, 1, 7, '<p>Del 01/03 al 31/03, empresa principal.</p>', '2021-04-12 10:10:00', 1),
(3, 1, 3, '<p>Se amplió el tiempo de espera del servicio de reportes y se reindexó la tabla de asientos. Por favor intente nuevamente.</p>', '2021-04-12 12:25:00', 1),
(4, 1, 7, '<p>Ya se generó correctamente, gracias.</p>', '2021-04-12 12:45:00', 1),
(5, 1, 3, 'Ticket Cerrado...', '2021-04-12 13:05:00', 1),
(6, 2, 5, '<p>Hola José, por favor acérquese a la oficina de TI con la laptop y el cargador para revisarlos.</p>', '2021-04-13 11:55:00', 1),
(7, 2, 8, '<p>Listo, dejé la laptop en TI.</p>', '2021-04-13 12:30:00', 1),
(8, 2, 5, '<p>El cargador estaba dañado. Se reemplazó por uno nuevo y la batería carga correctamente. Puede recoger su equipo.</p>', '2021-04-15 12:10:00', 1),
(9, 2, 5, 'Ticket Cerrado...', '2021-04-15 12:40:00', 1),
(10, 3, 4, '<p>Recibido Ana. ¿Qué perfil del sistema de planillas debe tener?</p>', '2021-04-13 11:55:00', 1),
(11, 3, 9, '<p>Perfil Asistente: solo consulta y registro de asistencias.</p>', '2021-04-13 12:20:00', 1),
(12, 3, 4, '<p>Usuario creado: drios. Correo: daniela.rios@example.com. La contraseña temporal se le entregará personalmente el lunes.</p>', '2021-04-14 12:00:00', 1),
(13, 3, 4, 'Ticket Cerrado...', '2021-04-14 12:10:00', 1),
(14, 4, 2, '<p>En unos minutos le llevamos un teclado de reemplazo.</p>', '2021-04-16 12:10:00', 1),
(15, 4, 2, '<p>Teclado reemplazado. Por favor confirme que todo funcione bien.</p>', '2021-04-16 12:55:00', 1),
(16, 4, 1, '<p>Funciona correctamente, gracias.</p>', '2021-04-16 13:10:00', 1),
(17, 4, 2, 'Ticket Cerrado...', '2021-04-16 13:20:00', 1),
(18, 5, 3, '<p>Estamos en camino. Al parecer el problema es el switch del rack del almacén.</p>', '2021-04-16 12:05:00', 1),
(19, 5, 3, '<p>El switch se reinició por un corte de energía y perdió la configuración. Se restauró desde el respaldo. Por favor validar.</p>', '2021-04-16 14:50:00', 1),
(20, 5, 10, '<p>Ya tenemos red en todas las PCs y en los lectores.</p>', '2021-04-16 15:10:00', 1),
(21, 5, 3, 'Ticket Cerrado...', '2021-04-16 15:20:00', 1),
(22, 6, 6, '<p>Voy a su oficina en este momento.</p>', '2021-04-19 14:15:00', 1),
(23, 6, 6, '<p>La cámara estaba deshabilitada en la configuración de privacidad de Windows. Ya quedó habilitada y probada en Teams.</p>', '2021-04-19 14:45:00', 1),
(24, 6, 6, 'Ticket Cerrado...', '2021-04-19 14:55:00', 1),
(25, 7, 5, '<p>¿Podría indicarnos el correo de la cuenta de Adobe del área para asignar la licencia?</p>', '2021-04-20 13:50:00', 1),
(26, 7, 12, '<p>La cuenta es marketing@example.com, Compras tiene los datos de la suscripción.</p>', '2021-04-20 16:10:00', 1),
(27, 7, 5, '<p>Photoshop instalado y activado con la licencia del área.</p>', '2021-04-21 10:10:00', 1),
(28, 7, 5, 'Ticket Cerrado...', '2021-04-21 10:30:00', 1),
(29, 8, 4, '<p>Para otorgar el acceso necesitamos la aprobación del jefe de Tesorería. ¿Podría pedirle que envíe un correo a soporte?</p>', '2021-04-21 11:00:00', 1),
(30, 8, 13, '<p>El Sr. Medina ya envió el correo de aprobación.</p>', '2021-04-21 13:10:00', 1),
(31, 8, 4, '<p>Acceso otorgado con permisos de lectura y escritura a la carpeta Tesorería del servidor de archivos.</p>', '2021-04-21 15:00:00', 1),
(32, 8, 4, 'Ticket Cerrado...', '2021-04-21 15:10:00', 1),
(33, 9, 5, '<p>¿El rollo de etiquetas es el mismo modelo de siempre?</p>', '2021-04-22 16:40:00', 1),
(34, 9, 14, '<p>Sí, cambié el rollo esta mañana.</p>', '2021-04-22 17:00:00', 1),
(35, 9, 5, '<p>El ribbon estaba colocado al revés. Se corrigió y se calibró el sensor. Imprime correctamente.</p>', '2021-04-23 16:10:00', 1),
(36, 9, 5, 'Ticket Cerrado...', '2021-04-23 16:30:00', 1),
(37, 10, 6, '<p>Su buzón está al 100% (50 GB). Le activaremos el archivo en línea y moveremos los correos de más de 2 años.</p>', '2021-04-23 09:30:00', 1),
(38, 10, 6, '<p>Archivo en línea habilitado; el buzón quedó al 38%. Ya puede recibir correos.</p>', '2021-04-23 10:25:00', 1),
(39, 10, 6, 'Ticket Cerrado...', '2021-04-23 10:30:00', 1),
(40, 11, 16, '<p>¿Hay alguna novedad? Necesito el archivo para enviar una cotización.</p>', '2021-04-27 02:20:00', 1),
(41, 11, 3, '<p>Disculpe la demora. Se reparó la instalación de Office y se agregó la carpeta de cotizaciones como ubicación de confianza.</p>', '2021-04-28 13:20:00', 1),
(42, 11, 16, '<p>Ya abre bien.</p>', '2021-04-28 15:50:00', 1),
(43, 11, 3, 'Ticket Cerrado...', '2021-04-28 16:40:00', 1),
(44, 12, 2, '<p>Le adjuntamos la guía de configuración de Outlook para celular. Recuerde que debe aprobar el inicio de sesión desde el autenticador.</p>', '2021-04-29 12:45:00', 1),
(45, 12, 1, '<p>Configurado, gracias.</p>', '2021-04-29 14:30:00', 1),
(46, 12, 2, 'Ticket Cerrado...', '2021-04-29 15:00:00', 1),
(47, 13, 3, '<p>Detectamos alto consumo de ancho de banda por actualizaciones de Windows. Se reprogramaron fuera del horario laboral.</p>', '2021-04-30 12:30:00', 1),
(48, 13, 7, '<p>Hoy en la mañana estuvo mejor.</p>', '2021-05-01 13:00:00', 1),
(49, 13, 3, 'Ticket Cerrado...', '2021-05-01 13:50:00', 1),
(50, 14, 6, '<p>No abra ningún archivo del USB. Desconectaremos su equipo de la red mientras realizamos el análisis.</p>', '2021-04-30 11:35:00', 1),
(51, 14, 6, '<p>Se eliminó un troyano del USB. Su equipo no fue infectado. Recomendamos no conectar USB de terceros.</p>', '2021-04-30 13:05:00', 1),
(52, 14, 6, 'Ticket Cerrado...', '2021-04-30 13:15:00', 1),
(53, 15, 4, '<p>Contraseña restablecida. La contraseña temporal se envió a su correo.</p>', '2021-05-03 08:40:00', 1),
(54, 15, 4, 'Ticket Cerrado...', '2021-05-03 08:45:00', 1),
(55, 16, 5, '<p>Se cambió el cable HDMI, pero continúa la falla. Se solicitará un monitor de reemplazo.</p>', '2021-05-04 17:10:00', 1),
(56, 16, 5, '<p>Monitor reemplazado por uno de 24 pulgadas.</p>', '2021-05-06 14:10:00', 1),
(57, 16, 5, 'Ticket Cerrado...', '2021-05-06 14:40:00', 1),
(58, 17, 3, '<p>Se envió la solicitud de compra al área de Compras. Tiempo estimado: 3 días hábiles.</p>', '2021-05-07 10:30:00', 1),
(59, 17, 3, '<p>La laptop llegó; estamos instalando el software estándar y la VPN.</p>', '2021-05-11 09:00:00', 1),
(60, 17, 3, '<p>Equipo entregado al Sr. Alberto Núñez con acta de entrega firmada.</p>', '2021-05-12 08:30:00', 1),
(61, 17, 3, 'Ticket Cerrado...', '2021-05-12 09:00:00', 1),
(62, 18, 2, '<p>Se reasignaron los permisos del módulo de Ventas a su usuario. Por favor intente nuevamente.</p>', '2021-05-11 10:45:00', 1),
(63, 18, 2, 'Ticket Cerrado...', '2021-05-11 11:35:00', 1),
(64, 18, 1, 'Ticket Re-Abierto...', '2021-05-12 10:05:00', 1),
(65, 18, 1, '<p>El error volvió a aparecer hoy: \"No tiene permisos para la serie F001\".</p>', '2021-05-12 10:07:00', 1),
(66, 18, 2, '<p>Faltaba asignar la serie de facturación F001 a su usuario. Ya está configurada.</p>', '2021-05-12 11:05:00', 1),
(67, 18, 1, '<p>Ahora sí registra correctamente.</p>', '2021-05-12 12:05:00', 1),
(68, 18, 2, 'Ticket Cerrado...', '2021-05-12 13:05:00', 1),
(69, 19, 4, '<p>La solicitud requiere aprobación de Gerencia. Ya se envió la consulta.</p>', '2021-05-13 18:00:00', 1),
(70, 19, 4, '<p>Aprobado. La licencia ya está asignada a su cuenta.</p>', '2021-05-16 14:40:00', 1),
(71, 19, 4, 'Ticket Cerrado...', '2021-05-16 15:00:00', 1),
(72, 20, 5, '<p>Se revisó el disco: está al 98% de su capacidad y tiene sectores dañados. Se reemplazará por un SSD.</p>', '2021-05-17 11:10:00', 1),
(73, 20, 5, '<p>SSD instalado y datos migrados. Por favor revise que estén todos sus archivos.</p>', '2021-05-18 08:40:00', 1),
(74, 20, 13, '<p>Está todo completo, muchas gracias.</p>', '2021-05-18 09:20:00', 1),
(75, 20, 5, 'Ticket Cerrado...', '2021-05-18 09:40:00', 1),
(76, 21, 3, '<p>Servidor encendido. Estamos verificando la integridad de la base de datos.</p>', '2021-05-20 07:30:00', 1),
(77, 21, 3, '<p>Base de datos verificada sin errores. Se adjunta el informe: la batería del UPS no soportó el corte y debe reemplazarse.</p>', '2021-05-20 10:30:00', 1),
(78, 21, 3, 'Ticket Cerrado...', '2021-05-20 10:50:00', 1),
(79, 22, 6, '<p>Se corrigieron los permisos de la carpeta de contratos para su usuario. Ya puede guardar.</p>', '2021-05-21 14:40:00', 1),
(80, 22, 6, 'Ticket Cerrado...', '2021-05-21 14:50:00', 1),
(81, 23, 4, '<p>Estamos esperando la aprobación de su jefatura para otorgar el acceso.</p>', '2021-05-24 11:30:00', 1),
(82, 23, 16, '<p>Ya le pedí que envíe el correo.</p>', '2021-05-24 15:00:00', 1),
(83, 24, 2, '<p>Se retiró el papel atascado. El rodillo de arrastre está desgastado y se solicitó el repuesto al proveedor.</p>', '2021-05-28 11:25:00', 1),
(84, 24, 1, '<p>Ok, quedo atento.</p>', '2021-05-28 11:55:00', 1),
(85, 25, 3, '<p>Recibido. Lo estamos revisando con el proveedor del ERP, ya que el tipo de cambio se carga automáticamente.</p>', '2021-05-31 17:10:00', 1),
(86, 25, 3, '<p>El proveedor confirmó un error en la actualización automática y enviará un parche esta semana.</p>', '2021-06-02 16:10:00', 1),
(87, 26, 5, '<p>Mañana a primera hora pasaremos a revisar el teléfono y el punto de red.</p>', '2021-06-02 14:20:00', 1),
(88, 27, 5, '<p>Revisamos los registros de eventos del sistema (adjuntos). Todo apunta a la fuente de poder; solicitamos el reemplazo.</p>', '2021-06-03 10:30:00', 1),
(89, 27, 10, '<p>Hoy se reinició 3 veces más.</p>', '2021-06-04 09:00:00', 1),
(90, 29, 2, '<p>El firewall bloquea estas páginas por política. Se solicitó a Seguridad de la Información la excepción para Marketing.</p>', '2021-06-07 16:30:00', 1),
(91, 30, 4, '<p>El bloqueo es del portal del banco y solo el banco puede desbloquearlo. Le compartimos el contacto del ejecutivo de cuenta.</p>', '2021-06-09 09:35:00', 1),
(92, 30, 13, '<p>Ya llamé; me piden una carta firmada por Gerencia.</p>', '2021-06-09 10:35:00', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_categoria`
--

DROP TABLE IF EXISTS `tm_categoria`;
CREATE TABLE IF NOT EXISTS `tm_categoria` (
  `cat_id` int NOT NULL AUTO_INCREMENT,
  `cat_nom` varchar(150) COLLATE utf8mb3_spanish_ci NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`cat_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `tm_categoria`
--

INSERT INTO `tm_categoria` (`cat_id`, `cat_nom`, `est`) VALUES
(1, 'Hardware', 1),
(2, 'Software', 1),
(3, 'Incidencia', 1),
(4, 'Petición de Servicio', 1),
(5, 'Correo y Comunicaciones', 1),
(6, 'Fax (Obsoleto)', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_notificacion`
--

DROP TABLE IF EXISTS `tm_notificacion`;
CREATE TABLE IF NOT EXISTS `tm_notificacion` (
  `not_id` int NOT NULL AUTO_INCREMENT,
  `usu_id` int NOT NULL,
  `not_mensaje` varchar(400) COLLATE utf8mb3_spanish_ci NOT NULL,
  `tick_id` int NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`not_id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `tm_notificacion`
--

INSERT INTO `tm_notificacion` (`not_id`, `usu_id`, `not_mensaje`, `tick_id`, `est`) VALUES
(1, 3, 'Se le ha asignado el ticket Nro : ', 1, 1),
(2, 5, 'Se le ha asignado el ticket Nro : ', 2, 1),
(3, 4, 'Se le ha asignado el ticket Nro : ', 3, 1),
(4, 2, 'Se le ha asignado el ticket Nro : ', 4, 1),
(5, 3, 'Se le ha asignado el ticket Nro : ', 5, 1),
(6, 6, 'Se le ha asignado el ticket Nro : ', 6, 1),
(7, 5, 'Se le ha asignado el ticket Nro : ', 7, 1),
(8, 4, 'Se le ha asignado el ticket Nro : ', 8, 1),
(9, 5, 'Se le ha asignado el ticket Nro : ', 9, 1),
(10, 6, 'Se le ha asignado el ticket Nro : ', 10, 1),
(11, 3, 'Se le ha asignado el ticket Nro : ', 11, 1),
(12, 2, 'Se le ha asignado el ticket Nro : ', 12, 1),
(13, 3, 'Se le ha asignado el ticket Nro : ', 13, 1),
(14, 6, 'Se le ha asignado el ticket Nro : ', 14, 1),
(15, 4, 'Se le ha asignado el ticket Nro : ', 15, 1),
(16, 5, 'Se le ha asignado el ticket Nro : ', 16, 1),
(17, 3, 'Se le ha asignado el ticket Nro : ', 17, 1),
(18, 2, 'Se le ha asignado el ticket Nro : ', 18, 1),
(19, 4, 'Se le ha asignado el ticket Nro : ', 19, 1),
(20, 5, 'Se le ha asignado el ticket Nro : ', 20, 1),
(21, 3, 'Se le ha asignado el ticket Nro : ', 21, 1),
(22, 6, 'Se le ha asignado el ticket Nro : ', 22, 1),
(23, 4, 'Se le ha asignado el ticket Nro : ', 23, 1),
(24, 2, 'Se le ha asignado el ticket Nro : ', 24, 1),
(25, 3, 'Se le ha asignado el ticket Nro : ', 25, 2),
(26, 5, 'Se le ha asignado el ticket Nro : ', 26, 1),
(27, 5, 'Se le ha asignado el ticket Nro : ', 27, 2),
(28, 6, 'Se le ha asignado el ticket Nro : ', 28, 2),
(29, 2, 'Se le ha asignado el ticket Nro : ', 29, 2),
(30, 4, 'Se le ha asignado el ticket Nro : ', 30, 2);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_prioridad`
--

DROP TABLE IF EXISTS `tm_prioridad`;
CREATE TABLE IF NOT EXISTS `tm_prioridad` (
  `prio_id` int NOT NULL AUTO_INCREMENT,
  `prio_nom` varchar(50) COLLATE utf8mb3_spanish_ci NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`prio_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `tm_prioridad`
--

INSERT INTO `tm_prioridad` (`prio_id`, `prio_nom`, `est`) VALUES
(1, 'Bajo', 1),
(2, 'Medio', 1),
(3, 'Alto', 1),
(4, 'Crítico', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_subcategoria`
--

DROP TABLE IF EXISTS `tm_subcategoria`;
CREATE TABLE IF NOT EXISTS `tm_subcategoria` (
  `cats_id` int NOT NULL AUTO_INCREMENT,
  `cat_id` int NOT NULL,
  `cats_nom` varchar(150) COLLATE utf8mb3_spanish_ci NOT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`cats_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `tm_subcategoria`
--

INSERT INTO `tm_subcategoria` (`cats_id`, `cat_id`, `cats_nom`, `est`) VALUES
(1, 1, 'Teclado y Mouse', 1),
(2, 1, 'Monitor', 1),
(3, 1, 'Computadora / Laptop', 1),
(4, 1, 'Impresora / Escáner', 1),
(5, 2, 'Instalación de Software', 1),
(6, 2, 'Microsoft Office', 1),
(7, 2, 'Sistema ERP', 1),
(8, 2, 'Antivirus', 1),
(9, 3, 'Corte de Red', 1),
(10, 3, 'Corte de Energía', 1),
(11, 3, 'Internet Lento', 1),
(12, 3, 'Virus / Malware', 1),
(13, 4, 'Creación de Usuario', 1),
(14, 4, 'Restablecer Contraseña', 1),
(15, 4, 'Acceso a Carpeta Compartida', 1),
(16, 4, 'Equipo Nuevo', 1),
(17, 5, 'Correo Electrónico', 1),
(18, 5, 'Teams / Videollamadas', 1),
(19, 5, 'Telefonía IP', 1),
(20, 6, 'Envío de Fax', 0),
(21, 1, 'Disquetera', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_ticket`
--

DROP TABLE IF EXISTS `tm_ticket`;
CREATE TABLE IF NOT EXISTS `tm_ticket` (
  `tick_id` int NOT NULL AUTO_INCREMENT,
  `usu_id` int NOT NULL,
  `cat_id` int NOT NULL,
  `cats_id` int NOT NULL,
  `tick_titulo` varchar(250) COLLATE utf8mb3_spanish_ci NOT NULL,
  `tick_descrip` mediumtext COLLATE utf8mb3_spanish_ci NOT NULL,
  `tick_estado` varchar(15) COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `fech_crea` datetime DEFAULT NULL,
  `usu_asig` int DEFAULT NULL,
  `fech_asig` datetime DEFAULT NULL,
  `tick_estre` int DEFAULT NULL,
  `tick_coment` varchar(300) COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `fech_cierre` datetime DEFAULT NULL,
  `prio_id` int DEFAULT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`tick_id`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `tm_ticket`
--

INSERT INTO `tm_ticket` (`tick_id`, `usu_id`, `cat_id`, `cats_id`, `tick_titulo`, `tick_descrip`, `tick_estado`, `fech_crea`, `usu_asig`, `fech_asig`, `tick_estre`, `tick_coment`, `fech_cierre`, `prio_id`, `est`) VALUES
(1, 7, 2, 7, 'Error al generar reporte de cierre mensual en el ERP', '<p>Al generar el reporte de cierre mensual en el módulo de Contabilidad del ERP aparece el mensaje \"Error 500: tiempo de espera agotado\". Necesito el reporte hoy para el cierre de mes.</p>', 'Cerrado', '2021-04-12 09:15:00', 3, '2021-04-12 09:40:00', 5, 'Muy rápida la atención, gracias.', '2021-04-12 13:05:00', 3, 1),
(2, 8, 1, 3, 'Laptop no carga la batería', '<p>La laptop muestra \"Conectado, no se está cargando\" y la batería ya está en 15%. Probé en otro tomacorriente y pasa lo mismo.</p>', 'Cerrado', '2021-04-13 10:40:00', 5, '2021-04-13 11:40:00', 4, 'Buena atención, aunque el cambio de cargador demoró un poco.', '2021-04-15 12:40:00', 2, 1),
(3, 9, 4, 13, 'Creación de usuario para nueva colaboradora de RRHH', '<p>El lunes 19/04 se incorpora la Srta. Daniela Ríos como Asistente de RRHH. Solicito la creación de su usuario de red, correo y acceso al sistema de planillas.</p>', 'Cerrado', '2021-04-13 11:10:00', 4, '2021-04-13 11:40:00', 5, 'Todo estuvo listo antes de que llegue la colaboradora.', '2021-04-14 12:10:00', 2, 1),
(4, 1, 1, 1, 'Teclas del teclado no responden', '<p>La tecla Ñ y la tecla Enter del teclado numérico no funcionan.</p>', 'Cerrado', '2021-04-16 11:20:00', 2, '2021-04-16 12:05:00', 4, 'Rápido cambio de teclado.', '2021-04-16 13:20:00', 1, 1),
(5, 10, 3, 9, 'Sin conexión de red en todo el almacén central', '<p>Ninguna PC ni lector de código de barras del almacén central tiene red. No podemos despachar pedidos.</p>', 'Cerrado', '2021-04-16 11:50:00', 3, '2021-04-16 12:00:00', 5, 'Excelente respuesta ante una emergencia.', '2021-04-16 15:20:00', 4, 1),
(6, 11, 5, 18, 'No funciona la cámara en Teams para reunión con el directorio', '<p>Tengo reunión con el directorio a las 3:00 p. m. y Teams indica que no encuentra la cámara.</p>', 'Cerrado', '2021-04-19 14:05:00', 6, '2021-04-19 14:13:00', 5, 'Me ayudaron justo a tiempo para la reunión.', '2021-04-19 14:55:00', 3, 1),
(7, 12, 2, 5, 'Instalación de Adobe Photoshop', '<p>Necesito Photoshop para editar las piezas de la campaña del Día de la Madre. El área ya cuenta con la licencia.</p>', 'Cerrado', '2021-04-20 09:30:00', 5, '2021-04-20 13:30:00', 3, 'Se instaló, pero demoró más de un día.', '2021-04-21 10:30:00', 1, 1),
(8, 13, 4, 15, 'Acceso a carpeta compartida de Tesorería', '<p>Solicito acceso a la carpeta compartida de Tesorería para revisar las conciliaciones bancarias.</p>', 'Cerrado', '2021-04-21 10:10:00', 4, '2021-04-21 10:45:00', 4, 'Conforme.', '2021-04-21 15:10:00', 2, 1),
(9, 14, 1, 4, 'Impresora de etiquetas imprime en blanco', '<p>La impresora de etiquetas del almacén avanza el rollo, pero las etiquetas salen en blanco.</p>', 'Cerrado', '2021-04-22 15:30:00', 5, '2021-04-22 16:20:00', 4, 'Ya imprime bien, gracias.', '2021-04-23 16:30:00', 2, 1),
(10, 15, 5, 17, 'Buzón de correo lleno, no puedo recibir mensajes', '<p>Me llegó un aviso de que mi buzón está lleno y los clientes me indican que sus correos rebotan.</p>', 'Cerrado', '2021-04-23 09:00:00', 6, '2021-04-23 09:20:00', 5, 'Solucionado rápidamente.', '2021-04-23 10:30:00', 3, 1),
(11, 16, 2, 6, 'Excel se cierra al abrir archivos con macros', '<p>Cada vez que abro el archivo de cotizaciones (con macros) Excel se cierra sin mostrar ningún mensaje.</p>', 'Cerrado', '2021-04-26 16:20:00', 3, '2021-04-27 09:00:00', 2, 'Tardaron mucho en atender y tuve que insistir.', '2021-04-28 16:40:00', 1, 1),
(12, 1, 5, 17, 'No puedo configurar el correo en el celular', '<p>Intento agregar mi correo corporativo en Outlook del celular y me dice que el servidor no responde.</p>', 'Cerrado', '2021-04-29 12:00:00', 2, '2021-04-29 12:30:00', 5, 'Muy amable el soporte.', '2021-04-29 15:00:00', 2, 1),
(13, 7, 3, 11, 'Internet muy lento en el área de Contabilidad', '<p>Desde ayer el internet está muy lento en todo el área. Las páginas del banco y de SUNAT no cargan.</p>', 'Cerrado', '2021-04-30 10:30:00', 3, '2021-04-30 11:10:00', 3, 'Mejoró, pero en las tardes todavía se pone lento.', '2021-05-01 13:50:00', 2, 1),
(14, 8, 3, 12, 'El antivirus detectó una amenaza al conectar mi USB', '<p>Al conectar el USB que me entregó un cliente, el antivirus mostró una alerta de amenaza.</p>', 'Cerrado', '2021-04-30 11:15:00', 6, '2021-04-30 11:30:00', 5, 'Gracias por revisar mi equipo y el USB.', '2021-04-30 13:15:00', 3, 1),
(15, 9, 4, 14, 'Restablecer contraseña del sistema de planillas', '<p>Olvidé mi contraseña del sistema de planillas y se bloqueó después de 3 intentos.</p>', 'Cerrado', '2021-05-03 08:20:00', 4, '2021-05-03 08:30:00', NULL, NULL, '2021-05-03 08:45:00', 1, 1),
(16, 10, 1, 2, 'Monitor parpadea constantemente', '<p>El monitor parpadea cada pocos segundos y a veces se apaga.</p>', 'Cerrado', '2021-05-04 14:40:00', 5, '2021-05-04 16:10:00', 4, 'Conforme con el cambio.', '2021-05-06 14:40:00', 2, 1),
(17, 11, 4, 16, 'Solicitud de laptop para el nuevo gerente comercial', '<p>El 14/05 ingresa el Sr. Alberto Núñez como Gerente Comercial. Se requiere laptop con Office, ERP y VPN.</p>', 'Cerrado', '2021-05-07 09:00:00', 3, '2021-05-07 10:00:00', 5, 'Equipo entregado y configurado, excelente.', '2021-05-12 09:00:00', 2, 1),
(18, 1, 2, 7, 'No puedo registrar pedidos en el ERP', '<p>Al grabar un pedido de venta en el ERP aparece el mensaje \"Acceso denegado\".</p>', 'Cerrado', '2021-05-11 10:05:00', 2, '2021-05-11 10:25:00', 4, 'Se resolvió, aunque tuve que reabrir el ticket.', '2021-05-12 13:05:00', 3, 1),
(19, 12, 5, 18, 'Solicito licencia de Microsoft 365 E3 para webinars en Teams', '<p>Marketing realizará webinars con clientes y necesitamos una licencia que permita registros y más de 300 asistentes.</p>', 'Cerrado', '2021-05-13 15:00:00', 4, '2021-05-13 17:00:00', 3, 'Se entregó la licencia, pero no hubo capacitación.', '2021-05-16 15:00:00', 1, 1),
(20, 13, 1, 3, 'Laptop muy lenta, tarda 10 minutos en encender', '<p>Mi laptop tarda unos 10 minutos en encender y los programas se congelan constantemente.</p>', 'Cerrado', '2021-05-17 09:40:00', 5, '2021-05-17 10:10:00', 5, 'Ahora la laptop funciona muy rápido.', '2021-05-18 09:40:00', 3, 1),
(21, 14, 3, 10, 'Corte de energía apagó el servidor del almacén', '<p>Hubo un corte de energía en la madrugada y el servidor del almacén no enciende. El sistema de inventario no está disponible.</p>', 'Cerrado', '2021-05-20 06:50:00', 3, '2021-05-20 06:55:00', 5, 'Muy buena reacción del equipo.', '2021-05-20 10:50:00', 4, 1),
(22, 15, 2, 6, 'Word no guarda documentos en la carpeta de contratos', '<p>Al guardar un contrato en la carpeta compartida de Contratos, Word indica que no tengo permisos.</p>', 'Cerrado', '2021-05-21 11:30:00', 6, '2021-05-21 12:15:00', NULL, NULL, '2021-05-21 14:50:00', 2, 1),
(23, 16, 4, 15, 'Acceso a carpeta de proveedores', '<p>Necesito acceso de lectura a la carpeta compartida de Proveedores para revisar contratos vigentes.</p>', 'Abierto', '2021-05-24 10:00:00', 4, '2021-05-24 11:00:00', NULL, NULL, NULL, 2, 1),
(24, 1, 1, 4, 'La impresora del segundo piso atasca el papel', '<p>La impresora del segundo piso atasca el papel en casi todas las impresiones de más de 5 hojas.</p>', 'Abierto', '2021-05-28 09:25:00', 2, '2021-05-28 10:05:00', NULL, NULL, NULL, 2, 1),
(25, 7, 2, 7, 'Diferencia de tipo de cambio en asientos del ERP', '<p>Los asientos en dólares de mayo se registran con un tipo de cambio distinto al publicado. Adjunto el detalle.</p>', 'Abierto', '2021-05-31 16:10:00', 3, '2021-05-31 16:40:00', NULL, NULL, NULL, 3, 1),
(26, 9, 5, 19, 'Anexo telefónico sin tono', '<p>El anexo 214 de RRHH no tiene tono desde esta mañana.</p>', 'Abierto', '2021-06-02 11:00:00', 5, '2021-06-02 14:00:00', NULL, NULL, NULL, 1, 1),
(27, 10, 1, 3, 'PC de despacho se reinicia sola', '<p>La PC de despacho se reinicia sin aviso varias veces al día y se pierden las guías que estábamos registrando.</p>', 'Abierto', '2021-06-03 08:30:00', 5, '2021-06-03 09:30:00', NULL, NULL, NULL, 2, 1),
(28, 11, 2, 5, 'Instalar Power BI Desktop', '<p>Necesito Power BI Desktop para revisar los tableros de ventas que prepara el área comercial.</p>', 'Abierto', '2021-06-07 15:20:00', 6, '2021-06-07 15:50:00', NULL, NULL, NULL, 2, 1),
(29, 12, 3, 11, 'No carga la plataforma de anuncios ni las redes sociales', '<p>Desde ayer no podemos ingresar a la plataforma de anuncios ni a las redes sociales de la empresa. Tenemos campañas activas.</p>', 'Abierto', '2021-06-07 15:50:00', 2, '2021-06-07 16:10:00', NULL, NULL, NULL, 3, 1),
(30, 13, 4, 14, 'Usuario bloqueado en el portal del banco', '<p>Mi usuario del portal de banca empresarial está bloqueado y hoy debo aprobar los pagos a proveedores.</p>', 'Abierto', '2021-06-09 09:05:00', 4, '2021-06-09 09:20:00', NULL, NULL, NULL, 3, 1),
(31, 14, 1, 1, 'Mouse inalámbrico no responde', '<p>El mouse inalámbrico dejó de responder. Ya cambié las pilas.</p>', 'Abierto', '2021-06-10 14:10:00', NULL, NULL, NULL, NULL, NULL, 1, 1),
(32, 1, 2, 8, 'El antivirus muestra licencia vencida', '<p>Al encender la PC aparece un aviso de que la licencia del antivirus venció.</p>', 'Abierto', '2021-06-10 14:40:00', NULL, NULL, NULL, NULL, NULL, 2, 1),
(33, 15, 4, 13, 'Usuario para practicante del área Legal', '<p>El 17/06 se incorpora un practicante a Legal. Solicito usuario de red y correo.</p>', 'Abierto', '2021-06-10 15:10:00', NULL, NULL, NULL, NULL, NULL, 2, 1),
(34, 16, 3, 9, 'Sin red en la sala de reuniones 3', '<p>Los puntos de red de la sala de reuniones 3 no tienen conexión y el proyector inalámbrico tampoco se conecta.</p>', 'Abierto', '2021-06-10 15:40:00', NULL, NULL, NULL, NULL, NULL, 3, 1),
(35, 8, 5, 17, 'Correos con adjuntos no llegan a los clientes', '<p>Los correos con adjuntos de más de 10 MB no llegan a los clientes. Adjunto el mensaje de rebote.</p>', 'Abierto', '2021-06-11 08:15:00', NULL, NULL, NULL, NULL, NULL, 3, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tm_usuario`
--

DROP TABLE IF EXISTS `tm_usuario`;
CREATE TABLE IF NOT EXISTS `tm_usuario` (
  `usu_id` int NOT NULL AUTO_INCREMENT,
  `usu_nom` varchar(150) COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `usu_ape` varchar(150) COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `usu_correo` varchar(150) COLLATE utf8mb3_spanish_ci NOT NULL,
  `usu_pass` varchar(150) COLLATE utf8mb3_spanish_ci NOT NULL,
  `rol_id` int DEFAULT NULL,
  `usu_telf` varchar(12) COLLATE utf8mb3_spanish_ci NOT NULL,
  `fech_crea` datetime DEFAULT NULL,
  `fech_modi` datetime DEFAULT NULL,
  `fech_elim` datetime DEFAULT NULL,
  `est` int NOT NULL,
  PRIMARY KEY (`usu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='Tabla Mantenedor de Usuarios';

--
-- Volcado de datos para la tabla `tm_usuario`
--

INSERT INTO `tm_usuario` (`usu_id`, `usu_nom`, `usu_ape`, `usu_correo`, `usu_pass`, `rol_id`, `usu_telf`, `fech_crea`, `fech_modi`, `fech_elim`, `est`) VALUES
(1, 'Usuario', 'Demo', 'usuario.demo@example.com', 'Xc32KUso76pgfo94OXxzc4EAMC+fqj8Q3Z4wSgFJrYY=', 1, '+51900000001', '2021-04-05 09:00:00', NULL, NULL, 1),
(2, 'Soporte', 'Demo', 'soporte.demo@example.com', 'RTj4Kwuub6YYY/Tk/VEWa4fCyYBaUapO49pNiKWzD1Q=', 2, '+51900000002', '2021-04-05 09:00:00', NULL, NULL, 1),
(3, 'Carlos', 'Mendoza Ríos', 'carlos.mendoza@example.com', 'kgFfCcgS372KkiHSoRNIGFjasaP74xoyyyunxwvJ8pU=', 2, '+51900000003', '2021-04-05 09:05:00', NULL, NULL, 1),
(4, 'Lucía', 'Paredes Vega', 'lucia.paredes@example.com', 'Ygin3dm78+yhfdlF0zM0MWfQ2UOKICWC5FeuK7qhVZQ=', 2, '+51900000004', '2021-04-05 09:10:00', NULL, NULL, 1),
(5, 'Jorge', 'Salazar Prado', 'jorge.salazar@example.com', 'CNSTxbzIoW2fJZmq/qFGpxazIf0eExaPTAoK8zYEbKw=', 2, '+51900000005', '2021-04-05 09:15:00', NULL, NULL, 1),
(6, 'Andrea', 'Quispe Lazo', 'andrea.quispe@example.com', 'wrokeH2lTMt1PGXQNuGZ1umc9YbghJ6HGhj9HMFju74=', 2, '+51900000006', '2021-04-06 10:00:00', NULL, NULL, 1),
(7, 'María', 'Fernández Soto', 'maria.fernandez@example.com', 'p3rJcetogO3CDjv+ok7WjJr8LaqOjo2DG/fnWsw2TpI=', 1, '+51900000007', '2021-04-07 08:30:00', NULL, NULL, 1),
(8, 'José', 'Ramírez Cueva', 'jose.ramirez@example.com', 'bH5aJu6Ee54M1detd01ZCxpYQKeXMUFpKLESzdxgvrE=', 1, '+51900000008', '2021-04-07 08:35:00', NULL, NULL, 1),
(9, 'Ana', 'Torres Medina', 'ana.torres@example.com', 'UORrh+SrXi30JK/Y522hmhYngHbdvqIWpnU73BKY8FA=', 1, '+51900000009', '2021-04-07 08:40:00', NULL, NULL, 1),
(10, 'Luis', 'Castillo Ñique', 'luis.castillo@example.com', 'MnDyVfJE5uELlZbz6OqAFb9FAytphCtTUyq28FUFCVE=', 1, '+51900000010', '2021-04-07 08:45:00', NULL, NULL, 1),
(11, 'Rosa', 'Huamán Díaz', 'rosa.huaman@example.com', 'C4kq44vNXI/+bNx5x1NM62wbDfSqC7puktKgQuQbF6I=', 1, '+51900000011', '2021-04-07 08:50:00', NULL, NULL, 1),
(12, 'Pedro', 'Vargas León', 'pedro.vargas@example.com', 'i61mwjS35mjmsjHp413zKP+MNfR8ujusV7p9Vq17q3w=', 1, '+51900000012', '2021-04-08 09:00:00', NULL, NULL, 1),
(13, 'Carmen', 'Rojas Alva', 'carmen.rojas@example.com', 'JQQ4Lh7zFfFBg9oztqXVlpLfH8kcpJBAKOdkr8mYW84=', 1, '+51900000013', '2021-04-08 09:05:00', NULL, NULL, 1),
(14, 'Diego', 'Flores Campos', 'diego.flores@example.com', 'gAr6foP7VJ/QJ6DknyGN+F3OXvizVrDp+lkyMmZgSuw=', 1, '+51900000014', '2021-04-08 09:10:00', NULL, NULL, 1),
(15, 'Patricia', 'Chávez Ruiz', 'patricia.chavez@example.com', '1kcpagAjErg0C0iKNuoj96/8KubZ8s3UOsB+LiQbG9c=', 1, '+51900000015', '2021-04-08 09:15:00', NULL, NULL, 1),
(16, 'Miguel', 'Sánchez Oré', 'miguel.sanchez@example.com', 'NInXF/dk+w8BeuSuB+k8Fl9eo9Nq1i+EN7AZAASBBIw=', 1, '+51900000016', '2021-04-09 11:00:00', NULL, NULL, 1),
(17, 'Ricardo', 'Gómez Pinto', 'ricardo.gomez@example.com', 'l8W3RExZvbv2+l6Owqj+7zhpgeToydK0AJU8cWi3PMQ=', 1, '+51900000017', '2021-04-09 11:05:00', NULL, '2021-05-07 17:30:00', 0);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
