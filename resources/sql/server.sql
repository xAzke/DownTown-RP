-- DownTown-RP - Esquema principal de base de datos (MySQL/MariaDB y SQLite via auto-init en sql)
-- Codificación: UTF-8

-- --------------------------------------------------------
-- Tabla `3dtext`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `3dtext` (
  `textID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `text` text NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  PRIMARY KEY (`textID`)
);

-- --------------------------------------------------------
-- Tabla `ajustes`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `ajustes` (
  `ajusteID` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` text NOT NULL,
  `valor` int(11) NOT NULL,
  PRIMARY KEY (`ajusteID`)
);

-- --------------------------------------------------------
-- Tabla `armas_suelo`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `armas_suelo` (
  `ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `model` int(10) UNSIGNED NOT NULL,
  `ammo` int(10) UNSIGNED NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dimension` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `characterID` int(10) UNSIGNED NOT NULL,
  PRIMARY KEY (`ID`)
);

-- --------------------------------------------------------
-- Tabla `banks`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `banks` (
  `bankID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rotation` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `skin` int(10) NOT NULL DEFAULT -1,
  PRIMARY KEY (`bankID`)
);

-- --------------------------------------------------------
-- Tabla `cabinas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `cabinas` (
  `cabinaID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rotation` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `skin` int(11) NOT NULL DEFAULT -1,
  `operativa` int(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (`cabinaID`)
);

-- --------------------------------------------------------
-- Tabla `characters`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `characters` (
  `characterID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `characterName` varchar(22) NOT NULL,
  `genero` int(11) NOT NULL DEFAULT 0,
  `edad` int(11) NOT NULL DEFAULT 0,
  `nivel` int(11) NOT NULL DEFAULT 1,
  `objetivos` text DEFAULT NULL,
  `userID` int(10) UNSIGNED NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `clothes` text DEFAULT NULL,
  `skin` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `andar` int(11) DEFAULT NULL,
  `rotation` float NOT NULL,
  `health` tinyint(3) UNSIGNED NOT NULL DEFAULT 100,
  `armor` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `money` bigint(20) UNSIGNED NOT NULL DEFAULT 700,
  `CKuIDStaff` int(11) NOT NULL DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `lastLogin` timestamp NULL DEFAULT NULL,
  `lastLogout` timestamp NULL DEFAULT NULL,
  `weapons` varchar(255) DEFAULT NULL,
  `job` varchar(20) DEFAULT NULL,
  `dni` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `languages` text DEFAULT NULL,
  `car_license` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `gun_license` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `boat_license` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `sed` int(10) UNSIGNED NOT NULL DEFAULT 100,
  `hambre` int(10) UNSIGNED NOT NULL DEFAULT 100,
  `cansancio` int(10) UNSIGNED NOT NULL DEFAULT 100,
  `gordura` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `musculatura` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `casadocon` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `tpd` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `nuevo` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `ajail` int(11) NOT NULL DEFAULT 0,
  `payday` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `color` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `barco_license` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `camion_license` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `condiciones` float NOT NULL DEFAULT 0,
  `yo` text DEFAULT NULL,
  `loteria` int(11) DEFAULT NULL,
  `banco` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `horas` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `gananciaCasino` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`characterID`)
);

-- --------------------------------------------------------
-- Tabla `character_to_factions`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `character_to_factions` (
  `characterID` int(10) UNSIGNED NOT NULL,
  `factionID` int(10) UNSIGNED NOT NULL,
  `factionLeader` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `factionRank` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `factionSueldo` int(4) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`characterID`,`factionID`)
);

-- --------------------------------------------------------
-- Tabla `concesionario`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `concesionario` (
  `registroID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `modelID` int(10) UNSIGNED NOT NULL,
  `vehicleID` int(10) UNSIGNED NOT NULL,
  `factionID` int(10) UNSIGNED NOT NULL,
  `precio` int(10) UNSIGNED NOT NULL,
  PRIMARY KEY (`registroID`)
);

-- --------------------------------------------------------
-- Tabla `condiciones`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `condiciones` (
  `cID` int(11) NOT NULL AUTO_INCREMENT,
  `version` float NOT NULL,
  `texto` text NOT NULL,
  PRIMARY KEY (`cID`)
);

INSERT IGNORE INTO `condiciones` (`cID`, `version`, `texto`) VALUES
(1, 1, 'NORMATIVA GENERAL DE DOWNTOWN ROLEPLAY.\r\n\r\nPor favor, consúltela vía web en https://foro.dt-mta.com');

-- --------------------------------------------------------
-- Tabla `construcciones`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `construcciones` (
  `construccionID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `tipoConstruccion` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  `charIDConstructor` int(10) UNSIGNED NOT NULL,
  `charIDTitular` int(10) UNSIGNED NOT NULL,
  `interiorID` int(10) UNSIGNED NOT NULL,
  `diasReforma` int(4) UNSIGNED NOT NULL,
  `inicioReforma` bigint(20) UNSIGNED NOT NULL,
  PRIMARY KEY (`construccionID`)
);

-- --------------------------------------------------------
-- Tabla `deposito`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `deposito` (
  `depositoID` int(11) NOT NULL AUTO_INCREMENT,
  `vehicleID` text NOT NULL,
  `modelo` text NOT NULL,
  `color` text NOT NULL,
  `propietario` text NOT NULL,
  `razon` text NOT NULL,
  `agente` text NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` text NOT NULL,
  PRIMARY KEY (`depositoID`)
);

-- --------------------------------------------------------
-- Tabla `dinero_sesiones`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `dinero_sesiones` (
  `sesionID` int(11) NOT NULL AUTO_INCREMENT,
  `characterID` int(11) NOT NULL,
  `userID` int(11) NOT NULL,
  `cantidadLogin` int(11) NOT NULL,
  `cantidadLogout` int(11) NOT NULL DEFAULT 0,
  `estadoSesion` int(11) NOT NULL DEFAULT 0,
  `timestampLogin` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `timestampLogout` timestamp NULL DEFAULT NULL,
  `resolucionCaso` text DEFAULT NULL,
  PRIMARY KEY (`sesionID`)
);

-- --------------------------------------------------------
-- Tabla `dropitems`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `dropitems` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `item` int(10) UNSIGNED NOT NULL,
  `value` bigint(20) UNSIGNED NOT NULL,
  `posx` float UNSIGNED NOT NULL,
  `posy` float UNSIGNED NOT NULL,
  `posz` float UNSIGNED NOT NULL,
  `interior` int(10) UNSIGNED NOT NULL,
  `dim` int(10) UNSIGNED NOT NULL,
  `ang` float UNSIGNED NOT NULL,
  PRIMARY KEY (`id`)
);

-- --------------------------------------------------------
-- Tabla `dudas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `dudas` (
  `dudaID` int(11) NOT NULL AUTO_INCREMENT,
  `userIDStaff` int(11) NOT NULL,
  `userIDUsuario` int(11) NOT NULL,
  `charIDUsuario` int(11) NOT NULL,
  `dudaPregunta` text NOT NULL,
  `dudaRespuesta` text NOT NULL,
  `valoracion` int(11) NOT NULL,
  `codigoIncidencia` int(11) NOT NULL,
  PRIMARY KEY (`dudaID`)
);

-- --------------------------------------------------------
-- Tabla `factions`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `factions` (
  `factionID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `groupID` int(10) UNSIGNED NOT NULL,
  `factionType` tinyint(3) UNSIGNED NOT NULL,
  `factionTag` varchar(10) NOT NULL,
  `factionPresupuesto` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`factionID`)
);

INSERT IGNORE INTO `factions` (`factionID`, `groupID`, `factionType`, `factionTag`, `factionPresupuesto`) VALUES
(1, 4, 1, 'PD', 84073),
(2, 5, 1, 'MD', 115660),
(3, 6, 2, 'WK', 76825),
(4, 7, 2, 'ND', 250544),
(5, 8, 1, 'GOB', 955178),
(6, 9, 1, 'JUST', 190400),
(7, 10, 2, 'TTL', 127264),
(8, 11, 2, 'TTP', 303275);

-- --------------------------------------------------------
-- Tabla `faction_ranks`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `faction_ranks` (
  `factionID` int(10) UNSIGNED NOT NULL,
  `factionRankID` int(10) UNSIGNED NOT NULL,
  `factionRankName` varchar(64) NOT NULL,
  PRIMARY KEY (`factionID`,`factionRankID`)
);

INSERT IGNORE INTO `faction_ranks` (`factionID`, `factionRankID`, `factionRankName`) VALUES
(1, 1, 'Ausencia Justificada'),
(1, 2, 'Agente en prácticas'),
(1, 3, 'Deputy Sheriff I'),
(1, 4, 'Deputy Sheriff  II'),
(1, 5, 'Deputy Sheriff III'),
(1, 6, 'Suboficial de Instrucción'),
(1, 7, 'Sargento I'),
(1, 8, 'Sargento II'),
(1, 9, 'Teniente I'),
(1, 10, 'Teniente II'),
(1, 11, 'Capitán'),
(1, 12, 'Coronel'),
(1, 13, 'Mayor'),
(1, 14, 'Sub - Sheriff'),
(1, 15, 'Sheriff'),
(2, 1, 'Ausencia Justificada'),
(2, 2, 'Practicante'),
(2, 3, 'Aux. de Enfermería'),
(2, 4, 'Médico/a III'),
(2, 5, 'Médico/a II'),
(2, 6, 'Médico/a I'),
(2, 7, 'Médico/a especialista'),
(2, 8, 'Instructor/a'),
(2, 9, 'Jefe/a de Enfermería'),
(2, 10, 'Coordinador/a'),
(2, 11, 'Sub Director/a'),
(2, 12, 'Director/a'),
(3, 1, 'Ausencia justificada'),
(3, 2, 'Mecánico en prácticas'),
(3, 3, 'Mecánico'),
(3, 4, 'Jefe de plantilla'),
(3, 5, 'Ingeniero mecánico'),
(3, 6, 'Encargado del taller'),
(3, 7, 'Sub-director'),
(3, 8, 'Gerente'),
(4, 1, 'Ausencia justificada'),
(4, 2, 'Becario'),
(4, 3, 'Periodista en prácticas'),
(4, 4, 'Asistente'),
(4, 5, 'Reportero'),
(4, 6, 'Locutor - Redactor'),
(4, 7, 'Periodista'),
(4, 8, 'Periodista destacado'),
(4, 9, 'Jefe de Plantilla'),
(4, 10, 'Encargado/a'),
(4, 11, 'Sub-director'),
(4, 12, 'Director'),
(6, 1, 'Abogado'),
(6, 2, 'Fiscal'),
(6, 3, 'Juez'),
(6, 4, 'Fiscal general'),
(7, 1, 'Ausencia justificada'),
(7, 2, 'Sancionado'),
(7, 3, 'Transportista en pruebas'),
(7, 4, 'Transportista'),
(7, 5, 'Transportista Medio'),
(7, 6, 'Transportista Avanzado'),
(7, 7, 'Transportista Veterano'),
(7, 8, 'Supervisor Vehicular'),
(7, 9, 'Gerente'),
(7, 10, 'Sub-Dueño'),
(7, 11, 'Dueño'),
(8, 1, 'Ausencia Injuistificada'),
(8, 2, 'Ausencia Justificada'),
(8, 3, 'Conductor  Aprendiz'),
(8, 4, 'Conductor'),
(8, 5, 'Conductor Destacado'),
(8, 6, 'RR.HH'),
(8, 7, 'Sub Director/a'),
(8, 8, 'Director/a');

-- --------------------------------------------------------
-- Tabla `fuelpoints`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `fuelpoints` (
  `fuelpointID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `posX` float NOT NULL,
  `posY` float NOT NULL,
  `posZ` float NOT NULL,
  `name` varchar(5) NOT NULL,
  PRIMARY KEY (`fuelpointID`)
);

-- --------------------------------------------------------
-- Tabla `historiales`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `historiales` (
  `historialID` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` text NOT NULL,
  `dni` text NOT NULL,
  `residencia` text NOT NULL,
  `profesion` text NOT NULL,
  `delitos` text NOT NULL,
  `agente` text NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`historialID`)
);

-- --------------------------------------------------------
-- Tabla `interiors`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `interiors` (
  `interiorID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `outsideX` float NOT NULL,
  `outsideY` float NOT NULL,
  `outsideZ` float NOT NULL,
  `outsideVehRX` float DEFAULT NULL,
  `outsideVehRY` float DEFAULT NULL,
  `outsideVehRZ` float DEFAULT NULL,
  `outsideInterior` tinyint(3) UNSIGNED NOT NULL,
  `outsideDimension` int(10) UNSIGNED NOT NULL,
  `insideX` float NOT NULL,
  `insideY` float NOT NULL,
  `insideZ` float NOT NULL,
  `insideVehRX` float DEFAULT NULL,
  `insideVehRY` float DEFAULT NULL,
  `insideVehRZ` float DEFAULT NULL,
  `insideInterior` tinyint(3) UNSIGNED NOT NULL,
  `interiorName` varchar(255) NOT NULL,
  `interiorType` tinyint(3) UNSIGNED NOT NULL,
  `interiorPrice` int(10) UNSIGNED NOT NULL,
  `interiorPriceCompra` int(11) NOT NULL DEFAULT 0,
  `characterID` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `locked` tinyint(3) NOT NULL DEFAULT 0,
  `dropoffX` float DEFAULT NULL,
  `dropoffY` float DEFAULT NULL,
  `dropoffZ` float DEFAULT NULL,
  `precintado` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `idasociado` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `alarma` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `camaras` int(11) NOT NULL DEFAULT 0,
  `recaudacion` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `productos` int(10) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`interiorID`)
);

-- --------------------------------------------------------
-- Tabla `items`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `items` (
  `index` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `owner` int(10) UNSIGNED NOT NULL,
  `item` bigint(20) UNSIGNED NOT NULL,
  `value` text NOT NULL,
  `value2` int(10) UNSIGNED DEFAULT NULL,
  `name` text DEFAULT NULL,
  PRIMARY KEY (`index`)
);

-- --------------------------------------------------------
-- Tabla `items_mochilas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `items_mochilas` (
  `index` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mochilaID` int(10) UNSIGNED NOT NULL,
  `item` int(10) UNSIGNED NOT NULL,
  `value` text NOT NULL,
  `value2` int(10) UNSIGNED DEFAULT NULL,
  `name` text DEFAULT NULL,
  PRIMARY KEY (`index`)
);

-- --------------------------------------------------------
-- Tabla `items_muebles`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `items_muebles` (
  `index` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `muebleID` int(10) UNSIGNED NOT NULL,
  `item` int(10) UNSIGNED NOT NULL,
  `value` text NOT NULL,
  `value2` int(10) UNSIGNED DEFAULT NULL,
  `name` text DEFAULT NULL,
  PRIMARY KEY (`index`)
);

-- --------------------------------------------------------
-- Tabla `licencias_armas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `licencias_armas` (
  `licenciaID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `cID` int(10) UNSIGNED NOT NULL,
  `cIDJusticia` int(10) UNSIGNED NOT NULL,
  `cost` int(10) UNSIGNED NOT NULL,
  `weapon` int(2) UNSIGNED NOT NULL,
  `status` int(1) UNSIGNED NOT NULL,
  `time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`licenciaID`)
);

-- --------------------------------------------------------
-- Tabla `maleteros`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `maleteros` (
  `index` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `vehicleID` int(10) UNSIGNED NOT NULL,
  `item` int(10) UNSIGNED NOT NULL,
  `value` text NOT NULL,
  `value2` int(10) UNSIGNED DEFAULT NULL,
  `name` text DEFAULT NULL,
  PRIMARY KEY (`index`)
);

-- --------------------------------------------------------
-- Tabla `mascotas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `mascotas` (
  `ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `raza` int(10) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `owner` int(10) UNSIGNED NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dimension` int(10) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`ID`)
);

-- --------------------------------------------------------
-- Tabla `mochilas_suelo`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `mochilas_suelo` (
  `mochilaID` int(10) UNSIGNED NOT NULL,
  `model` int(4) UNSIGNED NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dimension` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `characterID` int(10) UNSIGNED NOT NULL,
  PRIMARY KEY (`mochilaID`)
);

-- --------------------------------------------------------
-- Tabla `muebles`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `muebles` (
  `muebleID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rx` float NOT NULL,
  `ry` float NOT NULL,
  `rz` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `extra` int(10) NOT NULL DEFAULT 0,
  `skin` int(11) NOT NULL DEFAULT -1,
  `tipo` int(11) NOT NULL DEFAULT -1,
  PRIMARY KEY (`muebleID`)
);

-- --------------------------------------------------------
-- Tabla `multas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `multas` (
  `ind` int(11) NOT NULL AUTO_INCREMENT,
  `characterID` int(11) DEFAULT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `agente` text DEFAULT NULL,
  `estado` int(11) NOT NULL DEFAULT 1,
  `pagado` int(11) NOT NULL DEFAULT 0,
  `razon` text DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ind`)
);

-- --------------------------------------------------------
-- Tabla `objetivos`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `objetivos` (
  `objetivoID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `nivel` int(10) UNSIGNED NOT NULL,
  `titulo` text NOT NULL,
  `descripcion` text NOT NULL,
  PRIMARY KEY (`objetivoID`)
);

-- --------------------------------------------------------
-- Tabla `ordenes`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `ordenes` (
  `ordenID` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` text NOT NULL,
  `razon` text NOT NULL,
  `agente` text NOT NULL,
  `estado` text NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ordenID`)
);

-- --------------------------------------------------------
-- Tabla `periodicos`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `periodicos` (
  `periodicoID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rotation` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `skin` int(10) NOT NULL DEFAULT -1,
  `operativa` int(10) NOT NULL DEFAULT 1,
  PRIMARY KEY (`periodicoID`)
);

-- --------------------------------------------------------
-- Tabla `prestamos`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `prestamos` (
  `prestamoID` int(11) NOT NULL AUTO_INCREMENT,
  `tipo` int(11) NOT NULL,
  `objetoID` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `pagado` int(11) NOT NULL,
  `characterID` int(11) NOT NULL,
  `cuota` int(11) NOT NULL,
  `flimite` int(11) NOT NULL,
  PRIMARY KEY (`prestamoID`)
);

-- --------------------------------------------------------
-- Tabla `robos`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `robos` (
  `roboID` int(11) NOT NULL AUTO_INCREMENT,
  `userIDStaff` int(11) DEFAULT NULL,
  `charIDLadron` int(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  `objetoID` int(11) DEFAULT NULL,
  `model` int(11) NOT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `fecha` int(11) DEFAULT NULL,
  PRIMARY KEY (`roboID`)
);

-- --------------------------------------------------------
-- Tabla `sanciones`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `sanciones` (
  `sancionID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `userID` int(10) NOT NULL DEFAULT -1,
  `staffID` int(10) NOT NULL DEFAULT -1,
  `regla` int(10) NOT NULL DEFAULT -1,
  `validez` int(10) NOT NULL DEFAULT 1,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`sancionID`)
);

-- --------------------------------------------------------
-- Tabla `shops`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `shops` (
  `shopID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rotation` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL,
  `dimension` int(10) UNSIGNED NOT NULL,
  `configuration` varchar(45) NOT NULL,
  `skin` int(10) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`shopID`)
);

-- --------------------------------------------------------
-- Tabla `teleports`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `teleports` (
  `teleportID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `aX` float NOT NULL,
  `aY` float NOT NULL,
  `aZ` float NOT NULL,
  `aInterior` tinyint(3) UNSIGNED NOT NULL,
  `aDimension` int(10) UNSIGNED NOT NULL,
  `bX` float NOT NULL,
  `bY` float NOT NULL,
  `bZ` float NOT NULL,
  `bInterior` tinyint(3) UNSIGNED NOT NULL,
  `bDimension` int(10) UNSIGNED NOT NULL,
  `name` text DEFAULT NULL,
  PRIMARY KEY (`teleportID`)
);

-- --------------------------------------------------------
-- Tabla `tlf_contactos`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tlf_contactos` (
  `contacto_ID` int(11) NOT NULL AUTO_INCREMENT,
  `tlf_titular` int(11) NOT NULL,
  `nombre` text NOT NULL,
  `tlf_contacto` int(11) NOT NULL,
  PRIMARY KEY (`contacto_ID`)
);

-- --------------------------------------------------------
-- Tabla `tlf_data`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tlf_data` (
  `registro_ID` int(11) NOT NULL AUTO_INCREMENT,
  `apagado` int(11) NOT NULL DEFAULT 0,
  `numero` int(11) NOT NULL,
  `imei` bigint(20) NOT NULL,
  `titular` int(11) NOT NULL,
  `estado` int(11) NOT NULL,
  `agenda` text NOT NULL,
  PRIMARY KEY (`registro_ID`),
  UNIQUE (`numero`,`imei`)
);

-- --------------------------------------------------------
-- Tabla `tlf_llamadas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tlf_llamadas` (
  `llamada_ID` int(11) NOT NULL AUTO_INCREMENT,
  `tlf_emisor` int(11) NOT NULL,
  `tlf_receptor` int(11) NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `duracion` int(11) NOT NULL,
  PRIMARY KEY (`llamada_ID`)
);

-- --------------------------------------------------------
-- Tabla `tlf_sms`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tlf_sms` (
  `sms_ID` int(11) NOT NULL AUTO_INCREMENT,
  `tlf_receptor` int(11) DEFAULT NULL,
  `tlf_emisor` int(11) DEFAULT NULL,
  `msg` text DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`sms_ID`)
);

-- --------------------------------------------------------
-- Tabla `vehicles`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicles` (
  `vehicleID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `model` int(10) UNSIGNED NOT NULL,
  `posX` float NOT NULL,
  `posY` float NOT NULL,
  `posZ` float NOT NULL,
  `rotX` float NOT NULL,
  `rotY` float NOT NULL,
  `rotZ` float NOT NULL,
  `interior` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dimension` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `respawnPosX` float NOT NULL,
  `respawnPosY` float NOT NULL,
  `respawnPosZ` float NOT NULL,
  `respawnRotX` float NOT NULL,
  `respawnRotY` float NOT NULL,
  `respawnRotZ` float NOT NULL,
  `respawnInterior` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `respawnDimension` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `numberplate` varchar(8) NOT NULL,
  `health` int(10) UNSIGNED NOT NULL DEFAULT 1000,
  `color1` varchar(500) NOT NULL,
  `color2` varchar(500) NOT NULL,
  `color3` varchar(500) NOT NULL,
  `characterID` int(11) NOT NULL DEFAULT 0,
  `locked` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `engineState` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `lightsState` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `tintedWindows` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `fuel` float UNSIGNED NOT NULL DEFAULT 100,
  `pinturas` int(11) NOT NULL DEFAULT 3,
  `tunning` text DEFAULT NULL,
  `neon` int(11) DEFAULT NULL,
  `seguro` int(11) NOT NULL DEFAULT 0,
  `km` int(11) NOT NULL DEFAULT 0,
  `fasemotor` int(11) NOT NULL DEFAULT 0,
  `fasefrenos` int(11) NOT NULL DEFAULT 0,
  `localizador` int(1) NOT NULL DEFAULT 0,
  `alarma` int(11) NOT NULL DEFAULT 0,
  `marchas` int(1) NOT NULL DEFAULT 0,
  `cepo` int(1) NOT NULL DEFAULT 0,
  `diasLimpio` int(2) NOT NULL DEFAULT 0,
  `opcion` int(11) NOT NULL DEFAULT 2,
  `dias` int(11) NOT NULL DEFAULT 20,
  `inactivo` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`vehicleID`)
);

-- --------------------------------------------------------
-- Tabla `vehicles_averias`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicles_averias` (
  `registroID` int(11) NOT NULL AUTO_INCREMENT,
  `vehicleID` int(11) DEFAULT NULL,
  `operacionID` int(11) DEFAULT NULL,
  `mecanicoID` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`registroID`)
);

-- --------------------------------------------------------
-- Tabla `wcf1_group`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wcf1_group` (
  `groupID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `groupIDForo` int(11) DEFAULT NULL,
  `groupName` varchar(255) NOT NULL DEFAULT '',
  `canBeFactioned` tinyint(1) UNSIGNED NOT NULL DEFAULT 1,
  `priority` int(11) DEFAULT NULL,
  PRIMARY KEY (`groupID`)
);

INSERT IGNORE INTO `wcf1_group` (`groupID`, `groupIDForo`, `groupName`, `canBeFactioned`, `priority`) VALUES
(1, 1, 'Developers', 0, 1),
(2, 1, 'MTA Administrators', 0, 2),
(3, 2, 'GameOperator', 0, 3),
(4, 9, 'Palomino Creek Sheriff Dept', 1, 5),
(5, 10, 'Palomino Creek Medical Dept', 1, 5),
(6, 11, 'Palomino Creek Motor Workshop', 1, 5),
(7, 12, 'Palomino Creek FM', 1, 5),
(8, 13, 'Red County Govern', 1, 5),
(9, 14, 'Montgomery Court and Justice Dept', 1, 5),
(10, 15, 'Turbo Trans Logistics', 1, 5),
(11, 16, 'Montgomery Public Transport', 1, 5),
(12, 17, 'Helper', 0, 4);

-- --------------------------------------------------------
-- Tabla `wcf1_user`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wcf1_user` (
  `userID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` varchar(255) NOT NULL,
  `password` varchar(40) NOT NULL,
  `salt` varchar(40) NOT NULL,
  `secret` text DEFAULT NULL,
  `banned` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  `activationCode` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `activationReason` text DEFAULT NULL,
  `banReason` text DEFAULT NULL,
  `banUser` int(10) UNSIGNED DEFAULT NULL,
  `lastIP` varchar(15) DEFAULT NULL,
  `lastSerial` varchar(32) DEFAULT NULL,
  `regSerial2` varchar(32) DEFAULT NULL,
  `regIP` varchar(15) DEFAULT NULL,
  `regSerial` varchar(32) DEFAULT NULL,
  `userOptions` text DEFAULT NULL,
  `bs` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  `CUS` varchar(6) DEFAULT NULL,
  `migrado` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `shaderOptions` text DEFAULT NULL,
  `vipDays` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `vipSkin` int(11) NOT NULL DEFAULT -1,
  `vipSkinAdic` int(11) NOT NULL DEFAULT -1,
  `tjail` int(11) NOT NULL DEFAULT 0,
  `nuevo` int(11) NOT NULL DEFAULT 1,
  `dudas` int(11) NOT NULL DEFAULT 0,
  `valoracion` text DEFAULT NULL,
  `tiradas` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`userID`)
);

-- --------------------------------------------------------
-- Tabla `wcf1_user_to_groups`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wcf1_user_to_groups` (
  `userID` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `groupID` int(10) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`userID`,`groupID`)
);
