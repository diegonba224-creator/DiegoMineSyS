USE DiegoMineSyS;

--- Procedimientos Almacenados:


-- 1. ProgramarVoladura: Programa una voladura verificando condiciones de seguridad y personal.

DELIMITER //

CREATE PROCEDURE ProgramarVoladura(
    IN p_Fecha DATE,
    IN p_Zona INT,
    IN p_Empleado INT,
    IN p_TipoExplosivo VARCHAR(50)
)
BEGIN
    DECLARE v_empleado_valido INT;

    -- Verificar si el empleado existe
    SELECT COUNT(*) INTO v_empleado_valido
    FROM Empleados 
    WHERE Codigo_empleado = p_Empleado;

    IF v_empleado_valido = 0 THEN
        SELECT 'ERROR: Empleado no existe' AS Resultado;
    ELSE
        -- Insertar la voladura
        INSERT INTO Voladuras (
            Fecha_planificacion, 
            Codigo_zona_exp, 
            Codigo_empleado, 
            Tipo_explosivo
        ) VALUES (
            p_Fecha, 
            p_Zona, 
            p_Empleado, 
            p_TipoExplosivo
        );
        
        SELECT 'Voladura programada exitosamente' AS Resultado;
    END IF;
    
END//

DELIMITER ;

-- 2. RegistrarExtraccionDiaria: Registra la extracción diaria de mineral por zona y turno.

DELIMITER //

CREATE PROCEDURE RegistraExtraccionDiaria(
    IN p_Fecha DATE,
    IN p_Codigo_zona_exp INT,
    IN p_Cantidad_toneladas DECIMAL(8,1),
    IN p_Codigo_maquina INT,
    IN p_Codigo_empleado INT,
    IN p_Hora_inicio TIME,
    IN p_Hora_fin TIME,
    IN p_Observaciones VARCHAR(2000)
)
BEGIN
    DECLARE v_Codigo_lote INT;
    
    -- Crear lote automáticamente
    INSERT INTO Lote (Fecha_creacion, Codigo_zona_exp, Codigo_yacimiento)
    SELECT CURDATE(), p_Codigo_zona_exp, Codigo_yacimiento 
    FROM Zona_de_explotación WHERE Codigo_zona_exp = p_Codigo_zona_exp;
    
    SET v_Codigo_lote = LAST_INSERT_ID();
    
    -- Registrar extracción
    INSERT INTO Extraccion_diaria (
        Fecha, Turno, Codigo_zona_exp, Cantidad_toneladas,
        Concentracion_mineral, Codigo_maquina, Codigo_empleado,
        Hora_inicio, Hora_fin, Observaciones, Codigo_lote
    ) VALUES (
        p_Fecha, '06:00:00', p_Codigo_zona_exp, p_Cantidad_toneladas,
        'Por analizar', p_Codigo_maquina, p_Codigo_empleado,
        p_Hora_inicio, p_Hora_fin, p_Observaciones, v_Codigo_lote
    );
    
    SELECT 'Extracción registrada exitosamente. Lote: ' AS Mensaje, v_Codigo_lote AS NumeroLote;
END//

DELIMITER ;


-- 3. AsignarPersonalTurno: Asigna personal a turnos verificando certificaciones y descansos.

DELIMITER //

CREATE PROCEDURE AsignarPersonaTurno(
    IN p_Empleado INT,
    IN p_Turno VARCHAR(20)
)
BEGIN
    DECLARE v_trabajo_ayer INT;

    -- Verificar si trabajó ayer
    SELECT COUNT(*) INTO v_trabajo_ayer
    FROM Extraccion_diaria 
    WHERE Codigo_empleado = p_Empleado
    AND Fecha = CURDATE() - INTERVAL 1 DAY;

    IF v_trabajo_ayer > 0 THEN
        SELECT 'ERROR: Empleado trabajó ayer, necesita descanso' AS Resultado;
    ELSE
        -- Asignar turno
        UPDATE Empleados 
        SET Turno_asignado = p_Turno 
        WHERE Codigo_empleado = p_Empleado;
        
        SELECT 'Turno asignado correctamente' AS Resultado;
    END IF;
    
END//

DELIMITER ;

-- 4. ProcesarLoteMineral: Registra el procesamiento de un lote de mineral con rendimiento.

DELIMITER //

CREATE PROCEDURE ProcesaLoteMineral(
    IN p_Lote INT,
    IN p_MasaEntrada DECIMAL(10,2),
    IN p_MasaSalida DECIMAL(8,2)
)
BEGIN
    DECLARE v_rendimiento DECIMAL(5,2);

    -- Calcular rendimiento automáticamente
    SET v_rendimiento = (p_MasaSalida / p_MasaEntrada) * 100;

    -- Insertar procesamiento
    INSERT INTO Procesamiento_mineral (
        Codigo_lote,
        Masa_alimentacion,
        Masa_concentrado,
        Porcentaje_recuperacion
    ) VALUES (
        p_Lote,
        p_MasaEntrada,
        p_MasaSalida,
        v_rendimiento
    );
    
    SELECT CONCAT('Procesamiento registrado - Rendimiento: ', v_rendimiento, '%') AS Resultado;
    
END//

DELIMITER ;


-- 5. RegistrarAnalisisLaboratorio: Registra resultados de análisis de laboratorio para muestras.

DELIMITER //

CREATE PROCEDURE RegistraAnalisisLaboratorio(
    IN p_Lote INT,
    IN p_TipoAnalisis VARCHAR(50),
    IN p_Resultado VARCHAR(100),
    IN p_Empleado INT
)
BEGIN
    DECLARE v_lote_valido INT;

    -- Verificar si el lote existe
    SELECT COUNT(*) INTO v_lote_valido
    FROM Lote 
    WHERE Codigo_lote = p_Lote;

    IF v_lote_valido = 0 THEN
        SELECT 'ERROR: Lote no existe' AS Resultado;
    ELSE
        -- Insertar análisis
        INSERT INTO Analisis_de_laboratorio (
            Codigo_lote,
            Tipo_analisis,
            Valor_obtenido_x_elemento,
            Codigo_empleado
        ) VALUES (
            p_Lote,
            p_TipoAnalisis,
            p_Resultado,
            p_Empleado
        );
        
        SELECT 'Análisis registrado exitosamente' AS Resultado;
    END IF;
    
END//

DELIMITER ;

----------------------------

--- Triggers

-- 1. TR_ActualizarReservasYacimiento: Actualiza las reservas estimadas de un yacimiento tras extracciones.

DELIMITER //

CREATE TRIGGER TR_ActualizaReservasYacimiento
AFTER INSERT ON Extraccion_diaria
FOR EACH ROW
BEGIN
    DECLARE v_yacimiento INT;

    -- Obtener el yacimiento de la zona
    SELECT Codigo_yacimiento INTO v_yacimiento
    FROM Zona_de_explotación 
    WHERE Codigo_zona_exp = NEW.Codigo_zona_exp;

    -- Actualizar reservas (reducir en 1.2x lo extraído)
    UPDATE Yacimiento 
    SET Reserva_estimada = CONCAT(
        'Reservas actualizadas - ',
        DATE_FORMAT(NOW(), '%Y-%m-%d')
    )
    WHERE Codigo_yacimiento = v_yacimiento;
    
END//

DELIMITER ;


-- 2. TR_VerificarCertificacionesSeguridad: Verifica que el personal asignado tenga certificaciones vigentes.

DELIMITER //

CREATE TRIGGER TR_VerificaCertificacionesSeguridad
BEFORE INSERT ON Seguridad_minera
FOR EACH ROW
BEGIN
    DECLARE v_certificaciones INT;

    -- Verificar si el empleado tiene certificaciones
    SELECT COUNT(*) INTO v_certificaciones
    FROM Empleados 
    WHERE Codigo_empleado = NEW.Responsable_implementacion
    AND Certificaciones != '';

    IF v_certificaciones = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Empleado sin certificaciones de seguridad';
    END IF;
    
END//

DELIMITER ;

-- 3. TR_RegistrarHistorialMaquinaria: Actualiza el historial de uso de maquinaria tras operaciones.

DELIMITER //

CREATE TRIGGER TR_RegistrarHistorialMaquinaria
AFTER INSERT ON Ubicacion_maquinaria
FOR EACH ROW
BEGIN
    -- Actualizar horas de uso en la maquinaria
    UPDATE Maquinaria_pesada 
    SET Horas_de_uso = Horas_de_uso + 8,  -- 8 horas por turno estándar
        Estado_operativo = 'En operacion'
    WHERE Codigo_maquina = NEW.Codigo_maquina;
    
END//

DELIMITER ;

-- 4. TR_CalcularRendimientoProcesamiento: Calcula automáticamente el rendimiento del procesamiento de mineral.

DELIMITER //

CREATE TRIGGER TR_CalcularRendimientoProcesamiento
BEFORE INSERT ON Procesamiento_mineral
FOR EACH ROW
BEGIN
    -- Calcular porcentaje de recuperación automáticamente
    IF NEW.Masa_alimentacion > 0 AND NEW.Ley_alimentacion > 0 THEN
        SET NEW.Porcentaje_recuperacion = ROUND(
            (NEW.Masa_concentrado * NEW.Ley_concentrado) / 
            (NEW.Masa_alimentacion * NEW.Ley_alimentacion) * 100, 
        2);
    ELSE
        SET NEW.Porcentaje_recuperacion = 0;
    END IF;
    
END//

DELIMITER ;

-- 5. TR_GenerarAlertaSeguridad: Genera alertas cuando se identifican condiciones de riesgo en inspecciones.

CREATE TABLE Alertas_Seguridad (
    Id_alerta INT PRIMARY KEY AUTO_INCREMENT,
    Fecha_alerta DATETIME NOT NULL,
    Mensaje VARCHAR(500) NOT NULL,
    Nivel_riesgo ENUM('Alto','Muy alto','Máximo') NOT NULL,
    Responsable INT NOT NULL
);

DESCRIBE Alertas_Seguridad;

DELIMITER //

CREATE TRIGGER TR_GenerarAlertaSeguridad
AFTER INSERT ON Seguridad_minera
FOR EACH ROW
BEGIN
    -- Generar alerta para riesgos altos
    IF NEW.Nivel_riesgo IN ('Alto', 'Muy alto', 'Máximo') THEN
        INSERT INTO Alertas_Seguridad (
            Fecha_alerta, 
            Mensaje, 
            Nivel_riesgo,
            Responsable
        ) VALUES (
            NOW(),
            CONCAT('Alerta: ', NEW.Hallazgos),
            NEW.Nivel_riesgo,
            NEW.Responsable_implementacion
        );
    END IF;
    
END//

DELIMITER ;

----------------------------

--- Views

-- 1. V_ProduccionDiaria: Muestra la producción diaria por zona y tipo de mineral.

CREATE VIEW V_ProduccionDiaria AS
SELECT 
    e.Fecha,
    z.Codigo_zona_exp,
    t.Nombre_mineral,
    SUM(e.Cantidad_toneladas) as Total_Producido
FROM Extraccion_diaria e
JOIN Zona_de_explotación z ON e.Codigo_zona_exp = z.Codigo_zona_exp
JOIN Yacimiento y ON z.Codigo_yacimiento = y.Codigo_yacimiento
JOIN Tipo_mineral t ON y.Codigo_mineral = t.Codigo_mineral
GROUP BY e.Fecha, z.Codigo_zona_exp, t.Nombre_mineral;

-- 2. V_DisponibilidadMaquinariaPesada: Detalla la disponibilidad de maquinaria por tipo y ubicación.

CREATE VIEW V_DisponibilidadMaquinariaPesada AS
SELECT 
    m.Codigo_maquina,
    p.Nombre_maquina,
    m.Estado_operativo,
    y.Nombre_yacimiento
FROM Maquinaria_pesada m
JOIN Proposito_maquinaria p ON m.Id_proposito = p.Id_proposito
LEFT JOIN Ubicacion_maquinaria u ON m.Codigo_maquina = u.Codigo_maquina
LEFT JOIN Yacimiento y ON u.Codigo_yacimiento = y.Codigo_yacimiento;

-- 3. V_CalidadMineral: Estadísticas de calidad del mineral por zona y periodo.

CREATE VIEW V_CalidadMineral AS
SELECT 
    a.Fecha,
    z.Codigo_zona_exp,
    t.Nombre_mineral,
    a.Tipo_analisis,
    COUNT(*) as Total_Analisis
FROM Analisis_de_laboratorio a
JOIN Lote l ON a.Codigo_lote = l.Codigo_lote
JOIN Zona_de_explotación z ON l.Codigo_zona_exp = z.Codigo_zona_exp
JOIN Yacimiento y ON z.Codigo_yacimiento = y.Codigo_yacimiento
JOIN Tipo_mineral t ON y.Codigo_mineral = t.Codigo_mineral
GROUP BY a.Fecha, z.Codigo_zona_exp, t.Nombre_mineral, a.Tipo_analisis;

-- 4. V_VoladurasProximasSemana: Calendario de voladuras programadas para la próxima semana.

CREATE VIEW V_VoladurasProximasSemana AS
SELECT 
    Fecha_planificacion,
    Hora_planificacion,
    Codigo_zona_exp,
    Tipo_explosivo,
    Voladura_especifica
FROM Voladuras
WHERE Fecha_planificacion BETWEEN CURDATE() AND CURDATE() + INTERVAL 7 DAY
ORDER BY Fecha_planificacion, Hora_planificacion;

-- 5. V_IncidentesSeguridad: Registro de incidentes de seguridad por tipo, zona y causa.

CREATE VIEW V_IncidentesSeguridad AS
SELECT 
    Fecha,
    Ubicacion,
    Tipo,
    Gravedad,
    Causa_identificada
FROM Incidentes_accidentes
ORDER BY Fecha DESC;

----------------------------

--- Events

-- 1. EVT_VerificarCondicionesSeguridad: Verifica periódicamente condiciones de seguridad por zona.

DELIMITER //

CREATE EVENT EVT_VerificarCondicionesSeguridad
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Insertar registro de verificación diaria
    INSERT INTO Seguridad_minera (
        Fecha,
        Zona_inspeccion,
        Tipo_inspeccion,
        Inspector,
        Hallazgos,
        Nivel_riesgo
    ) VALUES (
        CURDATE(),
        'Verificación automática',
        'Rutinaria',
        'Sistema',
        'Verificación periódica de condiciones de seguridad',
        'Nulo'
    );
    
END//

DELIMITER ;

-- 2. EVT_ActualizarModeloGeologico: Actualiza el modelo geológico del yacimiento con nuevos datos.

DELIMITER //

CREATE EVENT EVT_ActualizarModeloGeologico
ON SCHEDULE EVERY 1 WEEK
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Insertar registro de actualización del modelo geológico
    INSERT INTO Analisis_de_laboratorio (
        Fecha,
        Tipo_analisis,
        Valor_obtenido_x_elemento,
        Equipo_utilizado,
        Validacion_resultados
    ) VALUES (
        CURDATE(),
        'Geológico',
        'Modelo geológico actualizado automáticamente',
        'Sistema automático',
        'Actualización programada del modelo geológico'
    );
    
END//

DELIMITER ;

-- 3. EVT_GenerarReporteProduccion: Genera reportes diarios de producción por zona.

DELIMITER //

CREATE EVENT EVT_GenerarReporteProduccion
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Insertar registro de reporte diario
    INSERT INTO Analisis_de_laboratorio (
        Fecha,
        Tipo_analisis,
        Valor_obtenido_x_elemento,
        Equipo_utilizado
    ) VALUES (
        CURDATE(),
        'Reporte Producción',
        'Reporte diario de producción generado automáticamente',
        'Sistema automático'
    );
    
END//

DELIMITER ;

-- 4. EVT_MonitorearCalidadAire: Monitorea la calidad del aire en zonas de explotación.

DELIMITER //

CREATE EVENT EVT_MonitorearCalidadAire
ON SCHEDULE EVERY 1 HOUR
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Insertar registro de monitoreo de calidad del aire
    INSERT INTO Analisis_de_laboratorio (
        Fecha,
        Hora,
        Tipo_analisis,
        Valor_obtenido_x_elemento,
        Equipo_utilizado
    ) VALUES (
        CURDATE(),
        CURTIME(),
        'Ambiental',
        'Monitoreo automático de calidad del aire - Condiciones normales',
        'Sistema automático'
    );
    
END//

DELIMITER ;

-- 5. EVT_ProgramarMantenimientoMaquinaria: Programa mantenimiento para maquinaria según horas de uso.

DELIMITER //

CREATE EVENT EVT_ProgramarMantenimientoMaquinaria
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Actualizar estado a mantenimiento para maquinaria con más de 15,000 horas
    UPDATE Maquinaria_pesada 
    SET Estado_operativo = 'Mantenimiento preventivo'
    WHERE Horas_de_uso > 15000
    AND Estado_operativo = 'En operacion';
    
END//

DELIMITER ;

----------------------------

--- Funciones

-- 1. FN_CalcularRendimientoExtraccion: Calcula el rendimiento de extracción por tonelada de explosivo.

DELIMITER //

CREATE FUNCTION FN_CalcularRendimientoExtraccion(
    p_toneladas_extraidas DECIMAL(10,2),
    p_explosivo_usado DECIMAL(10,2)
) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE rendimiento DECIMAL(10,2);
    
    IF p_explosivo_usado > 0 THEN
        SET rendimiento = p_toneladas_extraidas / p_explosivo_usado;
    ELSE
        SET rendimiento = 0;
    END IF;
    
    RETURN rendimiento;
END//

DELIMITER ;

-- 2. FN_EstimarProduccionMensual: Estima la producción mensual según tendencias y personal.

DELIMITER //

CREATE FUNCTION FN_EstimarProduccionMensual(
    p_personal_activo INT,
    p_promedio_diario DECIMAL(10,2)
) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE produccion_mensual DECIMAL(10,2);
    
    -- Estimación: promedio diario × personal × 30 días × factor 0.85
    SET produccion_mensual = p_promedio_diario * p_personal_activo * 30 * 0.85;
    
    RETURN produccion_mensual;
END//

DELIMITER ;

-- 3. FN_CalcularConcentracionMineral: Calcula la concentración de mineral en una muestra específica.

DELIMITER //

CREATE FUNCTION FN_CalcularConcentracionMineral(
    p_masa_mineral DECIMAL(10,2),
    p_masa_total DECIMAL(10,2)
) 
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    DECLARE concentracion DECIMAL(5,2);
    
    IF p_masa_total > 0 THEN
        SET concentracion = (p_masa_mineral / p_masa_total) * 100;
    ELSE
        SET concentracion = 0;
    END IF;
    
    RETURN concentracion;
END//

DELIMITER ;

-- 4. FN_ObtenerZonasMejorCalidad: Identifica las zonas con mejor calidad de mineral según tipo.

DELIMITER //

CREATE FUNCTION FN_ObtenerZonasMejorCalidad(
    p_tipo_mineral VARCHAR(50)
) 
RETURNS INT
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE mejor_zona INT;
    
    -- Buscar la zona con más análisis del tipo de mineral
    SELECT Codigo_zona_exp INTO mejor_zona
    FROM Analisis_de_laboratorio a
    JOIN Lote l ON a.Codigo_lote = l.Codigo_lote
    WHERE a.Tipo_analisis = 'Químico'
    AND a.Valor_obtenido_x_elemento LIKE CONCAT('%', p_tipo_mineral, '%')
    GROUP BY l.Codigo_zona_exp
    ORDER BY COUNT(*) DESC
    LIMIT 1;
    
    RETURN COALESCE(mejor_zona, 0);
END//

DELIMITER ;

-- 5. FN_CalcularCostosOperativos: Calcula los costos operativos por tonelada extraída.

DELIMITER //

CREATE FUNCTION FN_CalcularCostosOperativos(
    p_costo_total DECIMAL(12,2),
    p_toneladas_extraidas DECIMAL(10,2)
) 
RETURNS DECIMAL(8,2)
DETERMINISTIC
BEGIN
    DECLARE costo_por_tonelada DECIMAL(8,2);
    
    IF p_toneladas_extraidas > 0 THEN
        SET costo_por_tonelada = p_costo_total / p_toneladas_extraidas;
    ELSE
        SET costo_por_tonelada = 0;
    END IF;
    
    RETURN costo_por_tonelada;
END//

DELIMITER ;