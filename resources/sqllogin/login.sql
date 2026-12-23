-- DownTown-RP - Esquema de base de datos para login web (MySQL/MariaDB y SQLite via auto-init en sqllogin)
-- Codificación: UTF-8

-- --------------------------------------------------------
-- Tabla `ips_bloqueadas`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `ips_bloqueadas` (
  `registroID` int(11) NOT NULL AUTO_INCREMENT,
  `ip` text NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`registroID`)
);

-- --------------------------------------------------------
-- Tabla `sesiones`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `sesiones` (
  `sesionID` int(11) NOT NULL AUTO_INCREMENT,
  `regID` int(11) NOT NULL,
  `token` text NOT NULL,
  `ip` text NOT NULL,
  `time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` int(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (`sesionID`)
);

-- --------------------------------------------------------
-- Tabla `usuarios`
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `usuarios` (
  `registroID` int(11) NOT NULL AUTO_INCREMENT,
  `userIDIG` int(11) NOT NULL,
  `userIDForo` int(11) NOT NULL,
  `estado` int(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (`registroID`)
);
