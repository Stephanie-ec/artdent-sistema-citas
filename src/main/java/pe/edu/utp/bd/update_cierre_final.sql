-- ---------------------------------------------------------------------------
-- ArtDent - cierre final (Prioridad 1 y 2)
-- Ejecutar UNA vez sobre la base existente. No elimina bases ni datos.
--   1) P-06: columna COP (Colegio Odontológico del Perú) para odontólogos.
--   2) P-09: datos demo coherentes (el administrador tenía nombre y correo de
--      dos personas distintas).
-- Es idempotente: se puede volver a ejecutar sin error.
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS artdent_cierre_cop;
DELIMITER ;;
CREATE PROCEDURE artdent_cierre_cop()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'COP') THEN
    ALTER TABLE Usuario ADD COLUMN COP VARCHAR(6) NULL AFTER DebeCambiarClave;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS
                 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'COP_UNIQUE') THEN
    ALTER TABLE Usuario ADD UNIQUE KEY COP_UNIQUE (COP);
  END IF;
END;;
DELIMITER ;
CALL artdent_cierre_cop();
DROP PROCEDURE artdent_cierre_cop;

-- Odontólogo de demostración (idUsuario = 4): COP de ejemplo.
UPDATE Usuario SET COP = '12345' WHERE DNI = '70096374' AND (COP IS NULL OR COP = '');

-- Administrador de demostración: un solo nombre y su correo correspondiente.
UPDATE Usuario
SET Nombre = 'Ana', Apellido = 'Fernández Ruiz'
WHERE idUsuario = 1 AND DNI = '48223344';

-- Verificación rápida
SELECT idUsuario, Nombre, Apellido, DNI, CorreoElectronico, COP, Rol_idRol
FROM Usuario ORDER BY idUsuario;
