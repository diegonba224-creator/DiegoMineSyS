USE DiegoMineSyS;


SELECT * FROM tipo_mineral;
SELECT * FROM yacimiento;
SELECT * FROM coordenadas;
SELECT * FROM category_rock;
SELECT * FROM subcategory_rock;
SELECT * FROM informacion_roca;
SELECT * FROM Zona_de_explotación;
SELECT * FROM proposito_maquinaria;
SELECT * FROM maquinaria_pesada;
SELECT * FROM ubicacion_maquinaria;
SELECT * FROM cargo_empresarial;
SELECT * FROM especialidad_minera;
SELECT * FROM empleados;
SELECT * FROM equipo_seguridad;
SELECT * FROM empleado_equipo;
SELECT * FROM voladuras;
SELECT * FROM lote;
SELECT * FROM extraccion_diaria;
SELECT * FROM reactivos;
SELECT * FROM procesamiento_mineral;
SELECT * FROM analisis_de_laboratorio;
SELECT * FROM seguridad_minera;
SELECT * FROM visitantes;
SELECT * FROM incidentes_accidentes;

-- ¿Cuáles son todas las zonas de un yacimiento específico?

   -- Se crearon 44 Yacimientos, pero en los datos masivos solo se insertaron datos en 15 de ellos. Al consultar algun Yacimiento, es probable que no tenga datos ingresados.
SELECT 
    y.Nombre_yacimiento,
    z.Codigo_zona_exp
FROM Yacimiento y, Zona_de_explotación z
WHERE y.Codigo_yacimiento = z.Codigo_yacimiento;


SELECT 
    y.Nombre_yacimiento AS Yacimiento,
    z.Codigo_zona_exp AS Zona
FROM Yacimiento y, Zona_de_explotación z
WHERE y.Codigo_yacimiento = z.Codigo_yacimiento
ORDER BY y.Nombre_yacimiento, z.Codigo_zona_exp;

-- ¿Qué zonas tienen concentración mineral superior o igual a 0.5?

SELECT *
FROM Zona_de_explotación
WHERE Concentracion_mineral >= 0.5;


-- ¿Cuáles son las extracciones de cierto mineral en una fecha específica?

SELECT 
    e.Fecha,
    e.Cantidad_toneladas,
    e.Concentracion_mineral,
    y.Nombre_yacimiento,
    t.Nombre_mineral
FROM Extraccion_diaria e
JOIN Zona_de_explotación z ON e.Codigo_zona_exp = z.Codigo_zona_exp
JOIN Yacimiento y ON z.Codigo_yacimiento = y.Codigo_yacimiento
JOIN Tipo_mineral t ON y.Codigo_mineral = t.Codigo_mineral
WHERE e.Fecha BETWEEN '2024-01-01' AND '2024-10-31'
AND t.Nombre_mineral = 'Oro';

-- ¿Qué maquinaria no es de tipo excavadora ni volqueta?

SELECT *
FROM Proposito_maquinaria
WHERE Nombre_maquina NOT LIKE '%excavadora%' 
  AND Nombre_maquina NOT LIKE '%volqueta%';
  
-- ¿Cuáles son las extracciones realizadas en febrero de 2024?

SELECT *
FROM Extraccion_diaria
WHERE YEAR(Fecha) = 2024 AND MONTH(Fecha) = 2
ORDER BY Fecha;


-- ¿Qué empleados son Geólogos, Ingenieros de Minas o Técnicos en Explosivos?

SELECT 
    e.Codigo_empleado,
    e.Nombre,
    e.Apellido,
    c.Nombre_cargo,
    esp.Nombre_especialidad
FROM Empleados e
JOIN Cargo_empresarial c ON e.Id_cargo = c.Id_cargo
JOIN Especialidad_minera esp ON e.Id_especialidad = esp.Id_especialidad
WHERE c.Nombre_cargo = 'Geólogo'
   OR c.Nombre_cargo = 'Ingeniero de Minas'
   OR c.Nombre_cargo = 'Técnico en Explosivos'
ORDER BY c.Nombre_cargo, e.Apellido;

-- ¿Cuáles son los yacimientos con características "alta ley" u "oro" en su descripción?

SELECT 
    Codigo_yacimiento,
    Nombre_yacimiento,
    Reserva_estimada
FROM Yacimiento
WHERE Reserva_estimada LIKE '%alta ley%'
   OR Reserva_estimada LIKE '%Alta Ley%'
   OR Reserva_estimada LIKE '%oro%'
   OR Reserva_estimada LIKE '%Oro%'
   OR Nombre_yacimiento LIKE '%oro%'
   OR Nombre_yacimiento LIKE '%Oro%';
   
   -- ¿Qué voladuras no tienen resultados registrados?
   
SELECT 
    Codigo_voladura,
    Resultado
FROM Voladuras
WHERE Resultado IS NULL 
   OR Resultado = ''
   OR Resultado = 'Sin resultados';
   
-- ¿Cuáles son los análisis de laboratorio ordenados por tipo y fecha?

SELECT 
    Codigo_muestra,
    Fecha,
    Hora,
    Tipo_analisis
FROM Analisis_de_laboratorio
ORDER BY Tipo_analisis, Fecha DESC, Hora DESC;

-- ¿Cuál es la producción total por tipo de mineral y mes?

SELECT 
    t.Nombre_mineral AS Mineral,
    YEAR(e.Fecha) AS Año,
    MONTH(e.Fecha) AS Mes,
    SUM(e.Cantidad_toneladas) AS Produccion_Total_Toneladas,
    COUNT(*) AS Numero_Extracciones
FROM Extraccion_diaria e
JOIN Zona_de_explotación z ON e.Codigo_zona_exp = z.Codigo_zona_exp
JOIN Yacimiento y ON z.Codigo_yacimiento = y.Codigo_yacimiento
JOIN Tipo_mineral t ON y.Codigo_mineral = t.Codigo_mineral
GROUP BY t.Nombre_mineral, YEAR(e.Fecha), MONTH(e.Fecha)
ORDER BY Año DESC, Mes DESC, Produccion_Total_Toneladas DESC;