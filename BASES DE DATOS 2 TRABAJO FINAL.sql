CREATE DATABASE IF NOT EXISTS DiegoMineSyS;
USE DiegoMineSyS;


START TRANSACTION;

CREATE TABLE Tipo_mineral
(
	Codigo_mineral INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_mineral	VARCHAR(50) UNIQUE NOT NULL,
	Sistema_cristalino ENUM('Cúbico','Tetragonal','Ortorrómbico','Hexagonal','Trigonal','Monoclínico','Triclínico') NOT NULL,
	Dureza	DECIMAL(3, 1) NOT NULL CHECK (Dureza >= 0.0 AND Dureza <= 10.0),
	Densidad	DECIMAL(4, 2) NOT NULL CHECK (Densidad >= 0.0 AND Densidad <= 23.0),
	Color	VARCHAR(20) NOT NULL,
	Raya VARCHAR(15) NOT NULL,
	Tipo_brillo	ENUM('Metálico','Vítreo','Nacarado','Sedoso','Adamantino','Graso','Terroso','Resinoso') NOT NULL,
	Peso_especifico DECIMAL(4, 2) NOT NULL
);

DESCRIBE Tipo_mineral;

CREATE TABLE Yacimiento
(
	Codigo_yacimiento INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_yacimiento	VARCHAR (50) UNIQUE NOT NULL,
	Ubicacion	VARCHAR (2000) NOT NULL,
	Extension	VARCHAR (100) NOT NULL,
	Metodo_explotacion	ENUM('Room and Pillar',
		'Open Stope',
		'Cut and Fill',
		'Block Caving',
		'Longwall Mining',
		'Glory Hole',
		'Open Pit',
		'Quarrying',
		'Strip Mining',
		'Dragado',
		'In-Situ Leaching'
	) NOT NULL,
	Fecha_inicio	DATE NOT NULL,
	Reserva_estimada	VARCHAR(2000) NOT NULL,
	Vida_util	VARCHAR(500) NOT NULL,
	Estado_actual	ENUM('Yacimiento Virgen','Exploración Avanzada','Evaluación de Factibilidad','Desarrollo y Construcción','En Rampa de Producción','Producción a Plena Capacidad','Producción Optimizada','Operación Interrumpida Temporalmente','En Cuidado y Mantenimiento','En Proceso de Cierre Técnico','Post-Cierre','Reactivación','Reprocesamiento','Abandonado') NOT NULL,
	Codigo_mineral INTEGER NOT NULL,
	FOREIGN KEY (Codigo_mineral) REFERENCES tipo_mineral (Codigo_mineral)
);

DESCRIBE Yacimiento;

CREATE TABLE Coordenadas
(
	Id_coordenada INTEGER PRIMARY KEY AUTO_INCREMENT,
	Latitud DECIMAL(10, 8) NOT NULL CHECK (Latitud BETWEEN -90 AND 90),
	Longitud DECIMAL(11, 8) NOT NULL CHECK (Longitud BETWEEN -180 AND 180)
);

DESCRIBE Coordenadas;

CREATE TABLE Category_rock
(
	Id_categoria INTEGER PRIMARY KEY AUTO_INCREMENT,
	Roca VARCHAR(20) NOT NULL
);

DESCRIBE Category_rock;

CREATE TABLE Subcategory_rocK
(
	Id_subcategoria INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_subcategoria VARCHAR(100) NOT NULL,
	Categoria_roca INTEGER NOT NULL,
	FOREIGN KEY (Categoria_roca) REFERENCES Category_rock(Id_categoria)
);

DESCRIBE Subcategory_rock;

CREATE TABLE Informacion_roca
(
	Codigo_roca INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_roca	VARCHAR(100) NOT NULL,
	Dureza	VARCHAR(50),
	Densidad	VARCHAR(50),
	Descripcion	VARCHAR(2000) NOT NULL,
	Categoria_roca INTEGER NOT NULL,
	Subcategoria_roca INTEGER NOT NULL,
	FOREIGN KEY (Categoria_roca) REFERENCES Category_rock(Id_categoria),
	FOREIGN KEY (Subcategoria_roca) REFERENCES Subcategory_rock(Id_subcategoria)
);

DESCRIBE Informacion_roca;

CREATE TABLE Zona_de_explotación	
(
	Codigo_zona_exp INTEGER PRIMARY KEY AUTO_INCREMENT,
	Profundidad	VARCHAR (100) NOT NULL,
	Concentracion_mineral VARCHAR(2000) NOT NULL,
	Avance VARCHAR (1000) NOT NULL,
	Condiciones_geologicas 	VARCHAR(2000) NOT NULL,
	Codigo_yacimiento INTEGER NOT NULL,
	Id_coordenada INTEGER NOT NULL,
	FOREIGN KEY (Codigo_yacimiento) REFERENCES Yacimiento(Codigo_yacimiento),
	FOREIGN KEY (Id_coordenada) REFERENCES coordenadas (Id_coordenada)
);

DESCRIBE Zona_de_explotación;

CREATE TABLE Proposito_maquinaria
(
	Id_proposito INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_maquina VARCHAR(100) NOT NULL UNIQUE,
	Descripcion_maquina VARCHAR(100)
);

DESCRIBE proposito_maquinaria;

CREATE TABLE Maquinaria_pesada
(
	Codigo_maquina INTEGER PRIMARY KEY AUTO_INCREMENT,
	Numero_serie	VARCHAR(100) NOT NULL,
	Marca	VARCHAR(20) NOT NULL,
	Modelo VARCHAR (20) NOT NULL,
	Capacidad_operativa	VARCHAR(200) NOT NULL,
	Anio_fabricacion	INTEGER NULL,
	Horas_de_uso	INTEGER NOT NULL,
	Consumo_combustible	VARCHAR(100) NOT NULL,
	Estado_operativo 	ENUM('Mantenimiento preventivo','Mantenimiento predictivo','Revisión general','Mantenimiento no programado','En inspección','En espera de partes','Parada administrativa','En operacion','En tránsito') NOT NULL,
	Id_proposito INTEGER NOT NULL,
	FOREIGN KEY (Id_proposito) REFERENCES Proposito_maquinaria(Id_proposito)
);

DESCRIBE Maquinaria_pesada;

CREATE TABLE Ubicacion_maquinaria
(
	Id_movimiento INTEGER PRIMARY KEY AUTO_INCREMENT,
	Codigo_maquina INTEGER NOT NULL,
	Codigo_yacimiento INTEGER NOT NULL,
	Codigo_zona_exp INTEGER NOT NULL,
	Fecha_ubicacion	DATE NOT NULL,
	FOREIGN KEY (Codigo_maquina) REFERENCES Maquinaria_pesada(Codigo_maquina),
	FOREIGN KEY (Codigo_yacimiento) REFERENCES Yacimiento (Codigo_yacimiento),
	FOREIGN KEY (Codigo_zona_exp) REFERENCES Zona_de_explotación (Codigo_zona_exp),
	CHECK (Codigo_maquina IS NOT NULL OR Codigo_zona_exp IS NOT NULL)
);

DESCRIBE Ubicacion_maquinaria;

CREATE TABLE Cargo_empresarial
(
   Id_cargo INT PRIMARY KEY AUTO_INCREMENT,
   Nombre_cargo VARCHAR(100) NOT NULL UNIQUE,
   Nivel_jerarquico ENUM('Alta Dirección', 'Mando Medio', 'Supervisión','Inspector','Técnico', 'Operativo') NOT NULL,
   Area_laboral VARCHAR(50) NOT NULL
);

DESCRIBE Cargo_empresarial;

CREATE TABLE Especialidad_minera 
(
   Id_especialidad INT PRIMARY KEY AUTO_INCREMENT,
   Nombre_especialidad VARCHAR(100) NOT NULL UNIQUE,
   Categoria ENUM(
        'Operaciones Mineras',
        'Geología y Exploración', 
        'Mantenimiento',
        'Ingeniería de Minas',
        'Procesos Metalúrgicos',
        'Seguridad Industrial',
        'Medio Ambiente',
        'Logística y Soporte'
   ) NOT NULL,
   Descripcion VARCHAR(5000) NOT NULL
);

DESCRIBE Especialidad_minera;
   
CREATE TABLE Empleados
(
	Codigo_empleado INT PRIMARY KEY AUTO_INCREMENT,
	Nombre	VARCHAR(20) NOT NULL,
	Apellido	VARCHAR (20) NOT NULL,
	Tipo_id 	ENUM ('Cédula de ciudadanía','Cédula de extranjería','Pasaporte','PPT','Tarjeta de identidad') NOT NULL,
	Numero_id	VARCHAR(20) NOT NULL,
	Fecha_nacimiento	DATE NOT NULL,
	Direccion	VARCHAR(100) NOT NULL,
	Telefono	VARCHAR(20) NOT NULL,
	Id_cargo INTEGER NOT NULL,
	Id_especialidad INTEGER NOT NULL,
	Certificaciones	VARCHAR(500) NOT NULL,
	Turno_asignado ENUM('6am a 3pm','8am a 5pm','10pm a 7pm','12m a 8pm','2pm a 10pm','7pm a 5am','9pm a 6am') NOT NULL,
	Fecha_contratacion	DATE NOT NULL,
	FOREIGN KEY (Id_cargo) REFERENCES Cargo_empresarial(Id_cargo),
	FOREIGN KEY (Id_especialidad) REFERENCES Especialidad_minera (Id_especialidad)
);
ALTER TABLE Empleados 
ADD COLUMN Nombre_cargo VARCHAR(50) NOT NULL AFTER Id_cargo;

DESCRIBE Empleados;
    
CREATE TABLE Equipo_seguridad
(
	Codigo_equipo INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_equipo	VARCHAR(100) NOT NULL,	
	Categoria_equipo	ENUM('Protección para cabeza',
			'Protección respiratoria',
			'Protección auditiva',
			'Protección ocular y/o facial',
			'Ropa de protección',
			'Protección de las manos',
			'Protección de los pies',
			'Protección contra caídas',
			'Otros equipos esenciales'
	) 	NOT NULL,
	Descripcion	VARCHAR (500) NOT NULL,
	Fecha_adquisicion	DATE NOT NULL
);

DESCRIBE Equipo_seguridad;

CREATE TABLE Empleado_equipo
(
	Codigo_empleado INTEGER NOT NULL,
	Codigo_equipo INTEGER NOT NULL,
	Fecha_asignacion	DATE NOT NULL,
	Estado_asignacion	ENUM('En perfecto estado','En condiciones deficientes','En espera','En mantenimiento','Desaparecido') NOT NULL,
	FOREIGN KEY (Codigo_empleado) REFERENCES Empleados(Codigo_empleado),
	FOREIGN KEY (Codigo_equipo) REFERENCES Equipo_seguridad(Codigo_equipo)
);

DESCRIBE Empleado_equipo;

CREATE TABLE Voladuras
(
	Codigo_voladura INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha_planificacion	DATE NOT NULL,
	Hora_planificacion	TIME NOT NULL,
	Codigo_zona_exp INTEGER NOT NULL,
	Tipo_explosivo	ENUM('Dinamita','ANFO','Emulsiones','Hidrogeles','Agente de baja energía') NOT NULL,
	Cantidad_explosivo	VARCHAR(500) NOT NULL,
	Codigo_empleado INTEGER NOT NULL,
	Radio_seguro	VARCHAR(50) NOT NULL,
	Voladura_especifica	ENUM('De producción',
		'Controlada',
		'De desmonte',
		'A cielo abierto',
		'Subterránea',
		'En banco',
		'Diferencial',
		'Simultánea',
		'De micro o milisegundos',
		'De amortiguación',
		'De barrido',
		'De cámara'
	) NOT NULL,
	Resultado	VARCHAR(5000) NOT NULL,
	FOREIGN KEY(Codigo_zona_exp) REFERENCES Zona_de_explotación(Codigo_zona_exp),
	FOREIGN KEY(Codigo_empleado) REFERENCES empleados (Codigo_empleado)
);

DESCRIBE Voladuras;

CREATE TABLE Lote
(
	Codigo_lote INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha_creacion	DATE NOT NULL,
	Codigo_zona_exp INTEGER  NOT NULL, 
	Codigo_yacimiento INTEGER NOT NULL,
	FOREIGN KEY (Codigo_zona_exp) REFERENCES Zona_de_explotación(Codigo_zona_exp),
	FOREIGN KEY (Codigo_yacimiento) REFERENCES Yacimiento (Codigo_yacimiento)
);

DESCRIBE Lote;

CREATE TABLE Extraccion_diaria
(
	Codigo_extraccion INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha	DATE NOT NULL,
	Turno	TIME NOT NULL,
	Codigo_zona_exp INTEGER NOT NULL,
	Cantidad_toneladas	DECIMAL(8, 1) NOT NULL,
	Concentracion_mineral	VARCHAR(300) NOT NULL,
	Codigo_maquina INTEGER NOT NULL,
	Codigo_empleado INTEGER NOT NULL,
	Hora_inicio TIME NOT NULL,
	Hora_fin TIME NOT NULL,
	Horas_trabajadas DECIMAL(4,2) AS ( 
      CASE
         WHEN Hora_fin >= Hora_inicio THEN 
               TIMESTAMPDIFF(MINUTE, Hora_inicio, Hora_fin) / 60.0
         ELSE 
               (TIMESTAMPDIFF(MINUTE, Hora_inicio, '23:59:59') + 
               TIMESTAMPDIFF(MINUTE, '00:00:00', Hora_fin) + 60) / 60.0
        END
    ) STORED,
	Observaciones	VARCHAR(2000) NOT NULL,
	Codigo_lote INTEGER NOT NULL,
	FOREIGN KEY (Codigo_zona_exp) REFERENCES Zona_de_explotación(Codigo_zona_exp),
	FOREIGN KEY (Codigo_maquina) REFERENCES maquinaria_pesada(Codigo_maquina),
	FOREIGN KEY (Codigo_empleado) REFERENCES empleados(Codigo_empleado),
	FOREIGN KEY (Codigo_lote) REFERENCES Lote(Codigo_lote)
);

DESCRIBE Extraccion_diaria;

CREATE TABLE Reactivos
(
	Codigo_reactivo INTEGER PRIMARY KEY AUTO_INCREMENT,
	Nombre_reactivo VARCHAR(50) NOT NULL,
	Descripcion_reactivo VARCHAR(200) NOT NULL,
	Unidad_medida VARCHAR(20) NOT NULL
);
	
DESCRIBE Reactivos;	
	
	
CREATE TABLE Procesamiento_mineral
(
	Codigo_proceso INTEGER PRIMARY KEY AUTO_INCREMENT,
	Codigo_lote INTEGER NOT NULL,
	Fecha	DATE NOT NULL,
	Codigo_mineral INTEGER NOT NULL,
	Cantidad_procesada	INTEGER NOT NULL,
	Metodo_procesamiento	ENUM('Trituración',
		'Molienda',
		'Clasificación',
		'Mesa vibratoria',
		'Concentrador espiral',
		'Concentrador centrífugo',
		'Caja de pistón',
		'Separación magnética',
		'Separación por electrostática',
		'Flotación',
		'Lixiviación',
		'Precipitación', 
		'Extracción por solventes',
		'Electroobtención',
		'Pirometalurgia',
		'Hidrometalurgia',
		'Biometalurgia / Biolixiviación'
	) NOT NULL,
	Reactivo_usado	INTEGER NOT NULL,
	Cantidad_reactivo	VARCHAR(50) NOT NULL,
	Concentrado_obtenido	VARCHAR(500) NOT NULL,
	Masa_alimentacion DECIMAL(10,2) NOT NULL, 
   Ley_alimentacion DECIMAL(8,4) NOT NULL,  
   Masa_concentrado DECIMAL(8,2) NOT NULL,  
   Ley_concentrado DECIMAL(8,4) NOT NULL,   
   Ley_relaves DECIMAL(8,4),                
	Porcentaje_recuperacion DECIMAL(5,2) AS (
        CASE 
            WHEN Masa_alimentacion > 0 AND Ley_alimentacion > 0 THEN
                ROUND((Masa_concentrado * Ley_concentrado) / 
                      (Masa_alimentacion * Ley_alimentacion) * 100, 2)
            ELSE 0
        END
    ) STORED,
	Calidad_producto ENUM ('Premium','Estándar','Comercial','Marginal','Rechazado') NOT NULL,
	Codigo_empleado INTEGER NOT NULL,
	FOREIGN KEY (Codigo_lote) REFERENCES Lote(Codigo_lote),
	FOREIGN KEY (Codigo_mineral) REFERENCES tipo_mineral(Codigo_mineral),
	FOREIGN KEY (Reactivo_usado) REFERENCES Reactivos (Codigo_reactivo),
	FOREIGN KEY (Codigo_empleado) REFERENCES empleados (Codigo_empleado)
);

DESCRIBE Procesamiento_mineral;

CREATE TABLE Analisis_de_laboratorio
(
	Codigo_muestra INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha	DATE NOT NULL,
	Hora	TIME NOT NULL,
	Codigo_lote INTEGER NOT NULL,
	Tipo_analisis	ENUM('Químico','Mineralógico','De superficie y química de procesos','Físico y mecánico','Metalúrgico','Ambiental') NOT NULL,
	Valor_obtenido_x_elemento	VARCHAR(100) NOT NULL,
	Codigo_empleado INTEGER NOT NULL,
	Equipo_utilizado	ENUM('Espectrómetro de Emisión Óptica de Plasma',
		'Espectrómetro de Masas de Plasma',
		'Espectrómetro de Fluorescencia de Rayos X',
		'Espectrómetro de Absorción Atómica',
		'Analizador de Carbón y Azufre',
		'Horno de Copelación',
		'Microscopio Petrográfico',
		'Difractómetro de Rayos X',
		'Microscopio Electrónico de Barrido',
		'Microsonda Electrónica',
		'Tamizador o Ro-Tap',
		'Analizador de Tamaño de Partícula por Láser',
		'Picnómetro',
		'Celda de Flotación de Laboratorio',
		'Molino de Bond',
		'Agitadores y Reactores de Lixiviación',
		'Horno de Secado y Estufa'
	) NOT NULL,
	Validacion_resultados	VARCHAR(5000) NOT NULL,
	FOREIGN KEY(Codigo_lote) REFERENCES Lote(Codigo_lote),
	FOREIGN KEY(Codigo_empleado) REFERENCES empleados(Codigo_empleado)
);

DESCRIBE Analisis_de_laboratorio;

CREATE TABLE Seguridad_minera
(
	Codigo_inspeccion INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha	DATE NOT NULL,
	Zona_inspeccion	ENUM('Puesto de trabajo','Maquinaria y equipos','Instalaciones','Áreas comunes','Documentación','Seguridad y salud','Calidad') NOT NULL,
	Tipo_inspeccion	ENUM('Rutinaria','Específica') NOT NULL,
	Inspector	VARCHAR(20) NOT NULL,
	Hallazgos	VARCHAR(1000) NOT NULL,
	Tipo_riesgo	ENUM('Físico','Químico','Biológico','Ergonómico','Mecánico','Ambiental','Psicosocial') NOT NULL,
	Nivel_riesgo ENUM('Nulo','Insignificante','Menor','Moderado','Importante','Alto','Muy alto','Máximo') NOT NULL,
	Accion_correctiva	VARCHAR(2000) NOT NULL,
	Responsable_implementacion	INTEGER NOT NULL,
	Fecha_limite_implementar	DATE NOT NULL,
	FOREIGN KEY (Responsable_implementacion) REFERENCES empleados(Codigo_empleado)
);

DESCRIBE Seguridad_minera;

CREATE TABLE Visitantes
(
	Codigo_visita INTEGER PRIMARY KEY AUTO_INCREMENT,
	Id_visitante INTEGER NOT NULL,
	Nombre_visitante VARCHAR(20) NOT NULL,
	Apellido_visitante VARCHAR(20) NOT NULL,
	Motivo_visita VARCHAR(100) NOT NULL,
	Fecha_visita DATE NOT NULL,
	Hora_llegada TIME NOT NULL,
	Hora_salida TIME NOT NULL
);

DESCRIBE Visitantes;

CREATE TABLE Incidentes_accidentes
(
	Codigo_registro INTEGER PRIMARY KEY AUTO_INCREMENT,
	Fecha	DATE NOT NULL,
	Hora	TIME NOT NULL,
	Ubicacion	VARCHAR(100) NOT NULL,
	Tipo	ENUM('Incidente','Accidente') NOT NULL,
	Descripcion	VARCHAR(5000) NOT NULL,
	Persona_involucrada	ENUM('Empleado','Visitante','Contratista','Inspector','Cliente','Proveedor') NOT NULL,
	Gravedad ENUM( 'Leve','Moderada','Grave','Fatal') NOT NULL,
	Causa_identificada	VARCHAR(1000) NOT NULL,
	Consecuencias	VARCHAR(1000) NOT NULL,
	Atencion_medica_req	ENUM('No requerida','Primeros auxilios psicológicos','Primeros auxilios','Se remite a ARL','Reanimación','Urgencia hospitalaria') NOT NULL,
	Tiempo_inoperatividad	VARCHAR(1000) NOT NULL,
	Medidas_preventivas	VARCHAR(500) NOT NULL
);

DESCRIBE Incidentes_accidentes;

DESCRIBE Tipo_mineral;
DESCRIBE Yacimiento;
DESCRIBE Coordenadas;
DESCRIBE Category_rock;
DESCRIBE Subcategory_rock;
DESCRIBE Informacion_roca;
DESCRIBE Zona_de_explotación;
DESCRIBE Proposito_maquinaria;
DESCRIBE Maquinaria_pesada;
DESCRIBE Ubicacion_maquinaria;
DESCRIBE Cargo_empresarial;
DESCRIBE Especialidad_minera;
DESCRIBE Empleados;
DESCRIBE Equipo_seguridad;
DESCRIBE Empleado_equipo;
DESCRIBE Voladuras;
DESCRIBE Lote;
DESCRIBE Extraccion_diaria;
DESCRIBE Reactivos;
DESCRIBE Procesamiento_mineral;
DESCRIBE Analisis_de_laboratorio;
DESCRIBE Seguridad_minera;
DESCRIBE Seguridad_minera;
DESCRIBE Visitantes;
DESCRIBE Incidentes_accidentes;

INSERT INTO Tipo_mineral (Nombre_mineral, Sistema_cristalino, Dureza, Densidad, Color, Raya, Tipo_brillo, Peso_especifico) VALUES
-- Minerales metálicos
('Pirita', 'Cúbico', 6.5, 5.02, 'Amarillo latón', 'Negra', 'Metálico', 5.02),
('Galena', 'Cúbico', 2.5, 7.58, 'Gris plomo', 'Gris plomo', 'Metálico', 7.58),
('Calcopirita', 'Tetragonal', 3.5, 4.20, 'Amarillo dorado', 'Verde negruzco', 'Metálico', 4.20),
('Magnetita', 'Cúbico', 6.0, 5.18, 'Negro', 'Negra', 'Metálico', 5.18),
('Hematita', 'Trigonal', 6.0, 5.26, 'Negro rojizo', 'Rojo cereza', 'Metálico', 5.26),
('Esfalerita', 'Cúbico', 3.5, 4.10, 'Marrón oscuro', 'Marrón claro', 'Resinoso', 4.10),
('Cinabrio', 'Hexagonal', 2.5, 8.10, 'Rojo', 'Rojo', 'Adamantino', 8.10),
('Molibdenita', 'Hexagonal', 1.5, 4.70, 'Gris plomo', 'Gris plomo', 'Metálico', 4.70),

-- Minerales preciosos
('Oro', 'Cúbico', 2.5, 19.30, 'Amarillo', 'Amarilla', 'Metálico', 19.30),
('Plata', 'Cúbico', 2.5, 10.49, 'Blanca', 'Blanca', 'Metálico', 10.49),
('Platino', 'Cúbico', 4.5, 21.45, 'Gris acero', 'Gris acero', 'Metálico', 21.45),
('Diamante', 'Cúbico', 10.0, 3.52, 'Incoloro', 'Incoloro', 'Adamantino', 3.52),

-- Minerales de ganga y silicatos
('Cuarzo', 'Trigonal', 7.0, 2.65, 'Incoloro', 'Blanca', 'Vítreo', 2.65),
('Calcita', 'Trigonal', 3.0, 2.71, 'Incoloro', 'Blanca', 'Vítreo', 2.71),
('Fluorita', 'Cúbico', 4.0, 3.18, 'Varios colores', 'Blanca', 'Vítreo', 3.18),
('Apatito', 'Hexagonal', 5.0, 3.20, 'Verde azulado', 'Blanca', 'Vítreo', 3.20),
('Ortosa', 'Monoclínico', 6.0, 2.56, 'Rosa blanquecino', 'Blanca', 'Vítreo', 2.56),
('Albita', 'Triclínico', 6.5, 2.62, 'Blanco', 'Blanca', 'Vítreo', 2.62),
('Anortita', 'Triclínico', 6.5, 2.76, 'Blanco grisáceo', 'Blanca', 'Vítreo', 2.76),
('Biotita', 'Monoclínico', 3.0, 3.10, 'Negro marrón', 'Blanca', 'Nacarado', 3.10),
('Moscovita', 'Monoclínico', 3.0, 2.83, 'Incoloro', 'Blanca', 'Nacarado', 2.83),
('Talco', 'Monoclínico', 1.0, 2.80, 'Blanco verdoso', 'Blanca', 'Nacarado', 2.80),
('Yeso', 'Monoclínico', 2.0, 2.32, 'Incoloro', 'Blanca', 'Vítreo', 2.32),
('Baritina', 'Ortorrómbico', 3.5, 4.50, 'Incoloro', 'Blanca', 'Vítreo', 4.50),

-- Óxidos e hidróxidos
('Corindón', 'Trigonal', 9.0, 4.02, 'Varios colores', 'Blanca', 'Adamantino', 4.02),
('Casiterita', 'Tetragonal', 7.0, 7.00, 'Marrón negro', 'Blanca', 'Adamantino', 7.00),
('Goethita', 'Ortorrómbico', 5.5, 4.28, 'Marrón negro', 'Marrón', 'Adamantino', 4.28),
('Limonita', 'Amorfo', 5.0, 3.80, 'Marrón amarillento', 'Marrón', 'Terroso', 3.80),

-- Sulfatos y carbonatos
('Anglesita', 'Ortorrómbico', 3.0, 6.30, 'Incoloro', 'Blanca', 'Adamantino', 6.30),
('Cerusita', 'Ortorrómbico', 3.5, 6.55, 'Incoloro', 'Blanca', 'Adamantino', 6.55),
('Malaquita', 'Monoclínico', 4.0, 4.05, 'Verde', 'Verde claro', 'Sedoso', 4.05),
('Azurita', 'Monoclínico', 4.0, 3.77, 'Azul', 'Azul claro', 'Vítreo', 3.77),
('Rodocrosita', 'Trigonal', 4.0, 3.70, 'Rosa', 'Blanca', 'Vítreo', 3.70),

-- Elementos nativos adicionales
('Cobre', 'Cúbico', 3.0, 8.96, 'Rojo', 'Roja', 'Metálico', 8.96),
('Azufre', 'Ortorrómbico', 2.0, 2.07, 'Amarillo', 'Amarilla', 'Resinoso', 2.07),
('Grafito', 'Hexagonal', 2.0, 2.23, 'Negro', 'Negra', 'Metálico', 2.23),

-- Silicatos importantes
('Granate', 'Cúbico', 7.5, 4.20, 'Rojo oscuro', 'Blanca', 'Vítreo', 4.20),
('Olivino', 'Ortorrómbico', 7.0, 3.30, 'Verde oliva', 'Blanca', 'Vítreo', 3.30),
('Topacio', 'Ortorrómbico', 8.0, 3.55, 'Amarillo dorado', 'Blanca', 'Vítreo', 3.55),
('Turmalina', 'Trigonal', 7.5, 3.10, 'Negro verde', 'Blanca', 'Vítreo', 3.10),
('Zircón', 'Tetragonal', 7.5, 4.70, 'Marrón rojizo', 'Blanca', 'Adamantino', 4.70),

-- Minerales industriales
('Caolinita', 'Triclínico', 2.5, 2.60, 'Blanco', 'Blanca', 'Terroso', 2.60),
('Halita', 'Cúbico', 2.5, 2.16, 'Incoloro', 'Blanca', 'Vítreo', 2.16),
('Silvina', 'Cúbico', 2.5, 1.99, 'Incoloro', 'Blanca', 'Vítreo', 1.99),
('Criolita', 'Monoclínico', 3.0, 2.97, 'Incoloro', 'Blanca', 'Vítreo', 2.97),

-- Minerales de tierras raras
('Monacita', 'Monoclínico', 5.5, 5.30, 'Marrón amarillento', 'Blanca', 'Resinoso', 5.30),
('Bastnasita', 'Hexagonal', 5.0, 4.95, 'Amarillo marrón', 'Blanca', 'Vítreo', 4.95),

-- Minerales estratégicos
('Wolframita', 'Monoclínico', 5.0, 7.50, 'Negro marrón', 'Marrón', 'Metálico', 7.50),
('Scheelita', 'Tetragonal', 5.0, 6.10, 'Blanco amarillento', 'Blanca', 'Vítreo', 6.10),
('Columbita', 'Ortorrómbico', 6.0, 5.20, 'Negro', 'Marrón', 'Metálico', 5.20),
('Tantalita', 'Ortorrómbico', 6.5, 8.00, 'Negro', 'Marrón', 'Metálico', 8.00),

-- Minerales radioactivos
('Uraninita', 'Cúbico', 6.0, 9.50, 'Negro', 'Marrón', 'Metálico', 9.50),
('Carnotita', 'Monoclínico', 2.5, 4.50, 'Amarillo', 'Amarilla', 'Sedoso', 4.50),
('Autunita', 'Tetragonal', 3.0, 3.20, 'Amarillo verde', 'Amarilla', 'Nacarado', 3.20),

-- Minerales de colección
('Amatista', 'Trigonal', 7.0, 2.65, 'Violeta', 'Blanca', 'Vítreo', 2.65),
('Aguamarina', 'Hexagonal', 8.0, 2.70, 'Azul verde', 'Blanca', 'Vítreo', 2.70),
('Esmeralda', 'Hexagonal', 8.0, 2.80, 'Verde', 'Blanca', 'Vítreo', 2.80),
('Rubí', 'Trigonal', 9.0, 4.02, 'Rojo', 'Blanca', 'Adamantino', 4.02),
('Zafiro', 'Trigonal', 9.0, 4.02, 'Azul', 'Blanca', 'Adamantino', 4.02),

-- Minerales menos comunes
('Cobaltita', 'Ortorrómbico', 6.0, 6.30, 'Blanco plateado', 'Gris negruzco', 'Metálico', 6.30),
('Estibina', 'Ortorrómbico', 2.5, 4.60, 'Gris plomo', 'Gris plomo', 'Metálico', 4.60),
('Realgar', 'Monoclínico', 2.0, 3.56, 'Rojo', 'Rojo', 'Resinoso', 3.56),
('Orpimento', 'Monoclínico', 2.0, 3.49, 'Amarillo', 'Amarillo', 'Resinoso', 3.49),
('Vanadinita', 'Hexagonal', 3.0, 6.90, 'Rojo anaranjado', 'Blanca', 'Resinoso', 6.90),
('Wulfenita', 'Tetragonal', 3.0, 6.80, 'Naranja', 'Blanca', 'Resinoso', 6.80),

-- Minerales de arcilla
('Montmorillonita', 'Monoclínico', 2.0, 2.50, 'Blanco', 'Blanca', 'Terroso', 2.50),
('Ilita', 'Monoclínico', 2.5, 2.80, 'Blanco', 'Blanca', 'Terroso', 2.80),
('Clorita', 'Monoclínico', 3.0, 3.00, 'Verde', 'Verde', 'Nacarado', 3.00),

-- Zeolitas
('Clinoptilolita', 'Monoclínico', 4.0, 2.20, 'Blanco', 'Blanca', 'Vítreo', 2.20),
('Heulandita', 'Monoclínico', 4.0, 2.20, 'Blanco', 'Blanca', 'Vítreo', 2.20),

-- Minerales finales para completar
('Epidota', 'Monoclínico', 7.0, 3.40, 'Verde amarillento', 'Blanca', 'Vítreo', 3.40),
('Actinolita', 'Monoclínico', 6.0, 3.10, 'Verde', 'Blanca', 'Sedoso', 3.10),
('Tremolita', 'Monoclínico', 6.0, 3.00, 'Blanco grisáceo', 'Blanca', 'Sedoso', 3.00),
('Glaucofana', 'Monoclínico', 6.5, 3.20, 'Azul grisáceo', 'Blanca', 'Vítreo', 3.20),
('Rutilo', 'Tetragonal', 7.0, 4.25, 'Rojo marrón', 'Marrón', 'Adamantino', 4.25),
('Anatasa', 'Tetragonal', 6.0, 3.90, 'Marrón negruzco', 'Blanca', 'Adamantino', 3.90),
('Brookita', 'Ortorrómbico', 6.0, 4.10, 'Marrón', 'Blanca', 'Adamantino', 4.10);

-- Verificar la inserción
SELECT COUNT(*) as 'Total de minerales insertados' FROM Tipo_mineral;
SELECT * FROM Tipo_mineral ORDER BY Nombre_mineral;

INSERT INTO Yacimiento (Nombre_yacimiento, Ubicacion, Extension, Metodo_explotacion, Fecha_inicio, Reserva_estimada, Vida_util, Estado_actual, Codigo_mineral) VALUES
-- Yacimientos de Cobre (Chile)
('Escondida', 'Región de Antofagasta, Chile, Desierto de Atacama', '15,000 hectáreas', 'Open Pit', '1990-11-15', '32,000 millones de toneladas de mineral con 0.55% de cobre', 'Hasta 2050', 'Producción a Plena Capacidad', 3),
('Chuquicamata', 'Calama, Región de Antofagasta, Chile', '8,000 hectáreas', 'Open Pit', '1915-05-18', '11,800 millones de toneladas con 0.51% de cobre', 'Hasta 2060', 'Producción Optimizada', 3),
('El Teniente', 'Sewell, Región de O''Higgins, Chile', '3,000 hectáreas', 'Block Caving', '1905-03-22', '6,900 millones de toneladas con 0.86% de cobre', 'Hasta 2070', 'Producción a Plena Capacidad', 3),
('Collahuasi', 'Comuna de Pica, Región de Tarapacá, Chile', '12,500 hectáreas', 'Open Pit', '1999-04-10', '7,200 millones de toneladas con 0.81% de cobre', 'Hasta 2045', 'Producción Optimizada', 3),

-- Yacimientos de Oro (Perú, EE.UU., Sudáfrica)
('Yanacocha', 'Cajamarca, Perú, Cordillera de los Andes', '25,000 hectáreas', 'Open Pit', '1993-08-25', '1,200 millones de toneladas con 0.83 g/ton de oro', 'Hasta 2027', 'Producción Optimizada', 9),
('Carlin Trend', 'Nevada, Estados Unidos', '56,000 hectáreas', 'Open Pit', '1965-07-12', '2,500 millones de toneladas con 1.2 g/ton de oro', 'Hasta 2035', 'Producción a Plena Capacidad', 9),
('Witwatersrand', 'Johannesburgo, Sudáfrica', '45,000 hectáreas', 'Deep Level Mining', '1886-03-04', '45,000 toneladas de oro extraído históricamente', 'Hasta 2030', 'Producción Optimizada', 9),
('Pueblo Viejo', 'Sánchez Ramírez, República Dominicana', '10,400 hectáreas', 'Open Pit', '2012-01-15', '25.3 millones de onzas de oro', 'Hasta 2035', 'Producción a Plena Capacidad', 9),

-- Yacimientos de Plata (México, Perú)
('Fresnillo', 'Zacatecas, México', '8,750 hectáreas', 'Cut and Fill', '1554-09-08', '512 millones de onzas de plata', 'Hasta 2040', 'Producción a Plena Capacidad', 10),
('Cerro de Pasco', 'Pasco, Perú, Cordillera Central', '6,200 hectáreas', 'Open Pit', '1630-11-30', '280 millones de onzas de plata históricas', 'Hasta 2028', 'Operación Interrumpida Temporalmente', 10),
('Cannington', 'Queensland, Australia', '3,500 hectáreas', 'Open Stope', '1997-07-01', '258 millones de onzas de plata y plomo-zinc', 'Hasta 2032', 'Producción Optimizada', 10),

-- Yacimientos de Hierro (Brasil, Australia)
('Carajás', 'Pará, Brasil, Amazonía', '83,000 hectáreas', 'Open Pit', '1985-06-15', '18,000 millones de toneladas con 66% de hierro', 'Hasta 2060', 'Producción a Plena Capacidad', 5),
('Pilbara', 'Australia Occidental, Australia', '500,000 hectáreas', 'Open Pit', '1966-11-20', '24,000 millones de toneladas con 62% de hierro', 'Hasta 2070', 'Producción a Plena Capacidad', 5),
('Kiruna', 'Norrbotten, Suecia', '4,000 hectáreas', 'Block Caving', '1898-05-10', '1,800 millones de toneladas con 60% de hierro', 'Hasta 2035', 'Producción Optimizada', 5),

-- Yacimientos de Carbón (Colombia, China)
('Cerrejón', 'La Guajira, Colombia', '69,000 hectáreas', 'Strip Mining', '1985-02-14', '3,300 millones de toneladas de carbón térmico', 'Hasta 2034', 'Producción a Plena Capacidad', 23),
('Haerwusu', 'Mongolia Interior, China', '45,000 hectáreas', 'Open Pit', '2008-09-01', '1,730 millones de toneladas de carbón', 'Hasta 2040', 'Producción Optimizada', 23),
('Hunter Valley', 'Nueva Gales del Sur, Australia', '35,000 hectáreas', 'Open Pit', '1970-03-15', '1,200 millones de toneladas de carbón', 'Hasta 2030', 'Producción a Plena Capacidad', 23),

-- Yacimientos de Níquel (Nueva Caledonia, Canadá)
('Goro', 'Nueva Caledonia, Francia', '12,000 hectáreas', 'Open Pit', '2010-04-22', '120 millones de toneladas con 1.5% de níquel', 'Hasta 2045', 'Producción Optimizada', 56),
('Sudbury', 'Ontario, Canadá', '18,000 hectáreas', 'Cut and Fill', '1886-08-30', '1,600 millones de toneladas con 1.2% de níquel', 'Hasta 2050', 'Producción a Plena Capacidad', 56),

-- Yacimientos de Diamantes (Rusia, Botswana)
('Mir', 'República de Sajá, Rusia', '1,200 hectáreas', 'Open Pit', '1957-06-13', 'Producido 50% de diamantes mundiales históricamente', 'Hasta 2026', 'En Cuidado y Mantenimiento', 12),
('Jwaneng', 'Desierto de Kalahari, Botswana', '8,500 hectáreas', 'Open Pit', '1982-08-02', '350 millones de quilates de diamantes', 'Hasta 2035', 'Producción a Plena Capacidad', 12),
('Orapa', 'Botswana', '12,000 hectáreas', 'Open Pit', '1971-07-01', '400 millones de quilates de diamantes', 'Hasta 2030', 'Producción Optimizada', 12),

-- Yacimientos de Uranio (Kazajistán, Canadá)
('Inkai', 'Kazajistán', '25,000 hectáreas', 'In-Situ Leaching', '2009-05-15', '110,000 toneladas de uranio', 'Hasta 2040', 'Producción a Plena Capacidad', 60),
('McArthur River', 'Saskatchewan, Canadá', '3,500 hectáreas', 'Underground Mining', '1999-11-20', '400 millones de libras de U3O8', 'Hasta 2035', 'Producción Optimizada', 60),
('Ranger', 'Territorio del Norte, Australia', '7,900 hectáreas', 'Open Pit', '1981-09-01', '124,000 toneladas de uranio', 'Hasta 2025', 'En Proceso de Cierre Técnico', 60),

-- Yacimientos de Zinc-Plata (Bolivia, EE.UU.)
('San Cristóbal', 'Potosí, Bolivia, Altiplano', '7,500 hectáreas', 'Open Pit', '2007-06-15', '450 millones de onzas de plata y 8 millones de toneladas de zinc', 'Hasta 2030', 'Producción a Plena Capacidad', 6),
('Red Dog', 'Alaska, Estados Unidos', '4,200 hectáreas', 'Open Pit', '1989-07-25', '77 millones de toneladas con 17% de zinc y 5% de plomo', 'Hasta 2032', 'Producción Optimizada', 6),

-- Yacimientos en Exploración y Desarrollo
('Cobre Panama', 'Colón, Panamá', '13,600 hectáreas', 'Open Pit', '2019-02-26', '31 millones de toneladas de cobre', 'Hasta 2055', 'En Rampa de Producción', 3),
('Quebrada Blanca 2', 'Región de Tarapacá, Chile', '6,800 hectáreas', 'Open Pit', '2021-03-15', '5.8 millones de toneladas de cobre fino', 'Hasta 2060', 'Desarrollo y Construcción', 3),
('Donlin Gold', 'Alaska, Estados Unidos', '45,000 hectáreas', 'Open Pit', NULL, '39 millones de onzas de oro', '50 años proyectados', 'Evaluación de Factibilidad', 9),
('Caspiche', 'Región de Atacama, Chile', '3,200 hectáreas', 'Open Pit', NULL, '23 millones de onzas de oro y 5.8 millones de toneladas de cobre', '30 años proyectados', 'Exploración Avanzada', 9),

-- Yacimientos Cerrados o en Post-Cierre
('El Indio', 'Región de Coquimbo, Chile', '2,500 hectáreas', 'Open Pit', '1979-05-10', '6 millones de onzas de oro extraídas históricamente', 'Vida útil completada', 'Post-Cierre', 9),
('La Escondida', 'Zacatecas, México', '1,800 hectáreas', 'Underground', '1586-02-14', '1,000 millones de onzas de plata históricas', 'Vida útil completada', 'Abandonado', 10),
('Homestake', 'South Dakota, Estados Unidos', '3,000 hectáreas', 'Deep Level Mining', '1876-04-05', '40 millones de onzas de oro extraídas', 'Vida útil completada', 'Post-Cierre', 9),

-- Yacimientos de Tierras Raras (China, EE.UU.)
('Bayan Obo', 'Mongolia Interior, China', '48,000 hectáreas', 'Open Pit', '1958-07-01', '48 millones de toneladas de óxidos de tierras raras', 'Hasta 2045', 'Producción a Plena Capacidad', 57),
('Mountain Pass', 'California, Estados Unidos', '2,200 hectáreas', 'Open Pit', '1952-10-15', '20 millones de toneladas de tierras raras', 'Hasta 2035', 'Reactivación', 57),

-- Yacimientos de Litio (Chile, Australia)
('Salar de Atacama', 'Región de Antofagasta, Chile', '300,000 hectáreas', 'In-Situ Leaching', '1984-03-20', '9.2 millones de toneladas de carbonato de litio equivalente', 'Hasta 2060', 'Producción Optimizada', 35),
('Greenbushes', 'Australia Occidental, Australia', '2,500 hectáreas', 'Open Pit', '1888-11-08', '160 millones de toneladas con 2.8% de Li2O', 'Hasta 2045', 'Producción a Plena Capacidad', 35),

-- Yacimientos de Fosfatos (Marruecos, EE.UU.)
('Khourigba', 'Marruecos', '50,000 hectáreas', 'Open Pit', '1921-05-15', '50,000 millones de toneladas de fosfatos', 'Hasta 2100', 'Producción a Plena Capacidad', 16),
('Bone Valley', 'Florida, Estados Unidos', '40,000 hectáreas', 'Strip Mining', '1888-07-01', '1,200 millones de toneladas de fosfato', 'Hasta 2030', 'Producción Optimizada', 16),

-- Yacimientos de Estaño (Indonesia, Bolivia)
('Bangka', 'Indonesia', '15,000 hectáreas', 'Dredging', '1711-08-20', '1.5 millones de toneladas de estaño históricas', 'Hasta 2028', 'Producción Optimizada', 27),
('Cerro Rico', 'Potosí, Bolivia', '4,500 hectáreas', 'Underground', '1545-04-01', '60,000 toneladas de estaño y plata históricas', 'Hasta 2025', 'Operación Interrumpida Temporalmente', 27),

-- Yacimientos de Plomo-Zinc (Irlanda, EE.UU.)
('Navan', 'Condado de Meath, Irlanda', '2,800 hectáreas', 'Underground', '1977-09-15', '80 millones de toneladas con 10% de zinc y 2% de plomo', 'Hasta 2028', 'Producción Optimizada', 6),
('Tri-State District', 'Missouri-Kansas-Oklahoma, EE.UU.', '5,000 hectáreas', 'Underground', '1850-03-10', '500 millones de toneladas de mineral de zinc-plomo históricas', 'Vida útil completada', 'Post-Cierre', 6);

SELECT COUNT(*) as 'Total de yacimientos insertados' FROM Yacimiento;


INSERT INTO Coordenadas (Latitud, Longitud) VALUES
-- Yacimientos de Cobre (Chile) - Coordenadas reales
(-24.271111, -69.084167),   -- Escondida, Chile
(-22.290833, -68.901111),   -- Chuquicamata, Chile
(-34.085556, -70.382222),   -- El Teniente, Chile
(-20.954167, -68.625000),   -- Collahuasi, Chile
(-23.458333, -70.056944),   -- Quebrada Blanca 2, Chile
(8.900000, -79.700000),     -- Cobre Panama, Panamá

-- Yacimientos de Oro (Perú, EE.UU., Sudáfrica)
(-6.483333, -78.350000),    -- Yanacocha, Perú
(40.716667, -116.350000),   -- Carlin Trend, Nevada, USA
(-26.205556, 28.040278),    -- Witwatersrand, Sudáfrica
(19.033333, -70.516667),    -- Pueblo Viejo, República Dominicana
(62.450000, -157.016667),   -- Donlin Gold, Alaska, USA
(-30.183333, -70.483333),   -- El Indio, Chile
(-29.333333, -70.983333),   -- Caspiche, Chile

-- Yacimientos de Plata (México, Perú)
(23.166667, -102.866667),   -- Fresnillo, México
(-10.683333, -76.266667),   -- Cerro de Pasco, Perú
(-21.866667, 140.883333),   -- Cannington, Australia
(23.000000, -103.000000),   -- La Escondida, Zacatecas, México

-- Yacimientos de Hierro (Brasil, Australia, Suecia)
(-6.083333, -50.166667),    -- Carajás, Brasil
(-22.700000, 118.150000),   -- Pilbara, Australia
(67.850000, 20.200000),     -- Kiruna, Suecia

-- Yacimientos de Carbón (Colombia, China, Australia)
(11.083333, -72.666667),    -- Cerrejón, Colombia
(39.366667, 110.000000),    -- Haerwusu, China
(-32.916667, 151.750000),   -- Hunter Valley, Australia

-- Yacimientos de Níquel (Nueva Caledonia, Canadá)
(-22.250000, 166.833333),   -- Goro, Nueva Caledonia
(46.466667, -81.033333),    -- Sudbury, Canadá

-- Yacimientos de Diamantes (Rusia, Botswana)
(62.527222, 113.993056),    -- Mir, Rusia
(-24.521111, 24.693056),    -- Jwaneng, Botswana
(-21.433333, 25.333333),    -- Orapa, Botswana

-- Yacimientos de Uranio (Kazajistán, Canadá, Australia)
(43.000000, 70.000000),     -- Inkai, Kazajistán
(57.766667, -105.033333),   -- McArthur River, Canadá
(-12.683333, 132.933333),   -- Ranger, Australia

-- Yacimientos de Zinc-Plata (Bolivia, EE.UU.)
(-21.116667, -67.216667),   -- San Cristóbal, Bolivia
(68.075000, -162.858333),   -- Red Dog, Alaska, USA

-- Yacimientos de Tierras Raras (China, EE.UU.)
(41.766667, 110.000000),    -- Bayan Obo, China
(35.466667, -115.533333),   -- Mountain Pass, California, USA

-- Yacimientos de Litio (Chile, Australia)
(-23.500000, -68.250000),   -- Salar de Atacama, Chile
(-33.850000, 116.066667),   -- Greenbushes, Australia

-- Yacimientos de Fosfatos (Marruecos, EE.UU.)
(32.933333, -6.916667),     -- Khourigba, Marruecos
(27.500000, -82.000000),    -- Bone Valley, Florida, USA

-- Yacimientos de Estaño (Indonesia, Bolivia)
(-2.500000, 106.000000),    -- Bangka, Indonesia
(-19.616667, -65.750000),   -- Cerro Rico, Bolivia

-- Yacimientos de Plomo-Zinc (Irlanda, EE.UU.)
(53.650000, -6.683333),     -- Navan, Irlanda
(37.000000, -94.500000),    -- Tri-State District, USA

-- Coordenadas adicionales para zonas de explotación dentro de los mismos yacimientos
(-24.280000, -69.090000),   -- Zona Norte Escondida
(-24.260000, -69.080000),   -- Zona Sur Escondida
(-22.300000, -68.900000),   -- Chuquicamata Subterránea
(-34.090000, -70.380000),   -- El Teniente Sector Colon
(-20.950000, -68.620000),   -- Collahuasi Ujina
(-6.480000, -78.340000),    -- Yanacocha Carachugo
(-6.490000, -78.360000),    -- Yanacocha Maqui Maqui
(23.170000, -102.860000),   -- Fresnillo Saucito
(23.160000, -102.870000),   -- Fresnillo Pyramides
(-11.080000, -72.660000),   -- Cerrejón Norte
(11.090000, -72.680000),    -- Cerrejón Sur
(-22.260000, 166.840000),   -- Goro Plateau
(62.530000, 113.990000),    -- Mir Interno
(-24.520000, 24.690000),    -- Jwaneng Cut 3
(-23.510000, -68.260000),   -- Salar Norte
(-23.490000, -68.240000),   -- Salar Sur
(40.720000, -116.340000),   -- Carlin East
(40.710000, -116.360000),   -- Carlin West
(-26.210000, 28.035000),    -- Witwatersrand Central
(-26.200000, 28.045000),    -- Witwatersrand West
(19.035000, -70.510000),    -- Pueblo Viejo Monte Negro
(19.030000, -70.520000),    -- Pueblo Viejo Moore
(-10.680000, -76.260000),   -- Cerro de Pasco Open Pit
(-10.690000, -76.270000),   -- Cerro de Pasco Underground
(-21.115000, -67.220000),   -- San Cristóbal Este
(-21.118000, -67.215000),   -- San Cristóbal Oeste
(8.902000, -79.698000),     -- Cobre Panama Botija
(8.898000, -79.702000),     -- Cobre Panama Colina
(-33.855000, 116.070000),   -- Greenbushes Main
(-33.845000, 116.060000),   -- Greenbushes West
(46.470000, -81.030000),    -- Sudbury Copper Cliff
(46.463000, -81.036000),    -- Sudbury Creighton
(57.770000, -105.030000),   -- McArthur River Main
(57.763000, -105.040000),   -- McArthur River West
(35.470000, -115.530000),   -- Mountain Pass Main
(35.463000, -115.536000),   -- Mountain Pass South
(41.770000, 109.990000),    -- Bayan Obo Este
(41.760000, 110.010000),    -- Bayan Obo Oeste
(32.940000, -6.910000),     -- Khourigba Este
(32.930000, -6.920000),     -- Khourigba Oeste
(27.510000, -81.990000),    -- Bone Valley Norte
(27.490000, -82.010000),    -- Bone Valley Sur
(53.655000, -6.680000),     -- Navan Main
(53.645000, -6.690000),     -- Navan West
(67.855000, 20.195000),     -- Kiruna Main
(67.845000, 20.205000),     -- Kiruna South
(-21.435000, 25.330000),    -- Orapa Main
(-21.440000, 25.335000),    -- Orapa South
(-2.510000, 106.010000),    -- Bangka Main
(-2.490000, 105.990000),    -- Bangka West
(-19.620000, -65.745000),   -- Cerro Rico Central
(-19.615000, -65.755000),   -- Cerro Rico Norte
(37.010000, -94.490000),    -- Tri-State Main
(36.990000, -94.510000),    -- Tri-State West
(-12.685000, 132.935000),   -- Ranger Pit 1
(-12.680000, 132.930000),   -- Ranger Pit 3
(39.370000, 109.990000),    -- Haerwusu Norte
(39.360000, 110.010000),    -- Haerwusu Sur
(-32.920000, 151.745000),   -- Hunter Valley Norte
(-32.915000, 151.755000),   -- Hunter Valley Sur
(68.078000, -162.850000),   -- Red Dog Main
(68.072000, -162.865000),   -- Red Dog Aqqaluk
(43.005000, 69.995000),     -- Inkai Sector 1
(42.995000, 70.005000),     -- Inkai Sector 2
(-30.185000, -70.480000),   -- El Indio Main
(-30.180000, -70.485000),   -- El Indio Tambo
(-29.335000, -70.980000),   -- Caspiche Norte
(-29.330000, -70.985000),   -- Caspiche Sur
(62.455000, -157.015000),   -- Donlin Acma
(62.445000, -157.020000);   -- Donlin Lewis

SELECT COUNT(*) as 'Total de coordenadas insertadas' FROM Coordenadas;

-- Insertar los 3 grandes grupos de rocas en Category_rock
INSERT INTO Category_rock (Roca) VALUES 
('Ignea'),
('Metamorfica'),
('Sedimentaria');

SELECT COUNT(*) as 'Total de grupos de rocas' FROM Category_rock;
SELECT * FROM Category_rock;

-- Insertar datos masivos de subcategorías para rocas ígneas (Id_categoria = 1)
INSERT INTO Subcategory_rock (Nombre_subcategoria, Categoria_roca) VALUES 
('Granito', 1),
('Basalto', 1),
('Obsidiana', 1),
('Piedra pomez', 1),
('Diorita', 1),
('Gabro', 1),
('Riolita', 1),
('Andesita', 1),
('Sienita', 1),
('Granodiorita', 1),
('Peridotita', 1),
('Kimberlita', 1),
('Anortosita', 1),
('Pegmatita', 1),
('Dacita', 1),
('Traquita', 1),
('Escoria', 1),
('Toba volcanica', 1),
('Fonolita', 1),
('Latita', 1),
('Aplita', 1),
('Lamproita', 1),
('Komatiita', 1),
('Picrita', 1);

-- Insertar datos masivos de subcategorías para rocas metamórficas (Id_categoria = 2)
INSERT INTO Subcategory_rock (Nombre_subcategoria, Categoria_roca) VALUES 
('Esquisto', 2),
('Pizarra', 2),
('Gneis', 2),
('Marmol', 2),
('Cuarcita', 2),
('Anfibolita', 2),
('Serpentinita', 2),
('Filita', 2),
('Milomita', 2),
('Eclogita', 2),
('Hornfels', 2),
('Skarn', 2),
('Migmatita', 2),
('Granulita', 2),
('Blueschist', 2),
('Greenschist', 2),
('Talcoesquisto', 2),
('Cloritoesquisto', 2),
('Micacita', 2),
('Brecha de falla', 2),
('Cornubianita', 2),
('Mylonita', 2),
('Pseudotaquita', 2),
('Litchfieldita', 2);

-- Insertar datos masivos de subcategorías para rocas sedimentarias (Id_categoria = 3)
INSERT INTO Subcategory_rock (Nombre_subcategoria, Categoria_roca) VALUES 
('Arenisca', 3),
('Caliza', 3),
('Lutita', 3),
('Conglomerado', 3),
('Yeso', 3),
('Carbón', 3),
('Chert', 3),
('Brecha sedimentaria', 3),
('Dolomia', 3),
('Anhidrita', 3),
('Halita', 3),
('Argilita', 3),
('Limolita', 3),
('Grauvaca', 3),
('Arcilla', 3),
('Loess', 3),
('Silcreta', 3),
('Calcreta', 3),
('Travertino', 3),
('Pedernal', 3),
('Diatomita', 3),
('Radiolarita', 3),
('Caliza fosilifera', 3),
('Caliza coquinoides', 3),
('Lignito', 3),
('Antracita', 3),
('Turba', 3),
('Toba', 3),
('Ignimbrita', 3),
('Arenas bituminosas', 3),
('Estalactita', 3),
('Estalagmita', 3),
('Margas', 3),
('Flysch', 3),
('Molasa', 3);

SELECT COUNT(*) as 'Total de subgrupos de rocas' FROM Subcategory_rock;
SELECT * FROM Subcategory_rock;
-- Eliminar todos los registros
DELETE FROM Subcategory_rock;

-- Reiniciar el AUTO_INCREMENT a 1
ALTER TABLE Subcategory_rock AUTO_INCREMENT = 1;

-- Insertar datos masivos en Informacion_roca
INSERT INTO Informacion_roca (Nombre_roca, Dureza, Densidad, Descripcion, Categoria_roca, Subcategoria_roca) VALUES 

-- ROCAS ÍGNEAS (Categoria_roca = 1)
('Granito', '6-7', '2.63-2.75 g/cm³', 'Roca ígnea intrusiva de grano grueso a medio, compuesta principalmente de cuarzo, feldespato y mica. Muy utilizada en construcción y monumentos.', 1, 1),
('Basalto', '5-6', '2.8-3.0 g/cm³', 'Roca volcánica de color oscuro, de grano fino, rica en hierro y magnesio. Forma la mayor parte de la corteza oceánica.', 1, 2),
('Obsidiana', '5-5.5', '2.35-2.60 g/cm³', 'Vidrio volcánico natural formado por el rápido enfriamiento de lava rica en sílice. Con fractura concoidea y bordes muy cortantes.', 1, 3),
('Piedra Pómez', '6', '0.25-0.85 g/cm³', 'Roca volcánica vesicular extremadamente ligera, flota en el agua. Formada por lava con alto contenido en gases y sílice.', 1, 4),
('Diorita', '6-7', '2.8-3.0 g/cm³', 'Roca intrusiva de grano grueso, compuesta de plagioclasa, anfíbol y piroxeno. Color gris oscuro con manchas blancas y negras.', 1, 5),
('Gabro', '6-7', '2.85-3.12 g/cm³', 'Roca ígnea intrusiva de grano grueso, equivalente al basalto. Compuesta principalmente de plagioclasa cálcica y piroxeno.', 1, 6),
('Andesita', '5-6', '2.5-2.8 g/cm³', 'Roca volcánica de grano fino, intermedia entre basalto y riolita. Común en zonas de subducción y estratovolcanes.', 1, 8),
('Riolita', '6-7', '2.4-2.6 g/cm³', 'Roca volcánica félsica de grano fino, equivalente volcánico del granito. Color claro y textura afanítica a vítrea.', 1, 7),

-- ROCAS METAMÓRFICAS (Categoria_roca = 2)
('Mármol', '3-4', '2.6-2.8 g/cm³', 'Roca metamórfica formada a partir de caliza o dolomía, compuesta principalmente de calcita. Apreciada en escultura y construcción.', 2, 4),
('Pizarra', '2.5-4', '2.6-2.9 g/cm³', 'Roca metamórfica de grano muy fino con fuerte foliación. Se divide en láminas delgadas, ideal para tejados y pizarras.', 2, 2),
('Gneis', '6-7', '2.6-3.0 g/cm³', 'Roca metamórfica de alto grado con bandas características de minerales claros y oscuros. Textura foliada bien desarrollada.', 2, 3),
('Cuarcita', '7', '2.65-2.8 g/cm³', 'Roca metamórfica formada a partir de arenisca rica en cuarzo. Extremadamente dura y resistente a la meteorización química.', 2, 5),
('Esquisto', '4-5', '2.5-2.9 g/cm³', 'Roca metamórfica foliada con minerales laminares visibles como mica y clorita. Textura esquistosa bien desarrollada.', 2, 1),
('Anfibolita', '5-6', '2.9-3.2 g/cm³', 'Roca metamórfica compuesta principalmente de anfíbol y plagioclasa. Formada por metamorfismo de rocas básicas.', 2, 6),
('Serpentinita', '3-4', '2.5-2.6 g/cm³', 'Roca metamórfica formada por alteración de peridotita. Color verde característico y textura fibrosa o masiva.', 2, 7),
('Filita', '2-3', '2.6-2.8 g/cm³', 'Roca metamórfica de grado intermedio entre pizarra y esquisto. Superficie lustrosa por cristales de mica muy finos.', 2, 8),

-- ROCAS SEDIMENTARIAS (Categoria_roca = 3)
('Arenisca', '6-7', '2.0-2.6 g/cm³', 'Roca sedimentaria detrítica compuesta principalmente de granos de arena cementados. Muy porosa y permeable.', 3, 1),
('Caliza', '3-4', '2.3-2.7 g/cm³', 'Roca sedimentaria compuesta principalmente de calcita. Se forma en ambientes marinos y reacciona con ácido clorhídrico.', 3, 2),
('Lutita', '2-3', '2.0-2.6 g/cm³', 'Roca sedimentaria de grano muy fino, incluye arcillitas y limolitas. La roca sedimentaria más abundante.', 3, 3),
('Conglomerado', '5-6', '2.4-2.7 g/cm³', 'Roca sedimentaria con clastos redondeados de más de 2 mm en una matriz de grano fino. Similar a cemento natural.', 3, 4),
('Yeso', '2', '2.3-2.4 g/cm³', 'Roca sedimentaria evaporítica compuesta de sulfato de calcio hidratado. Se utiliza en construcción y agricultura.', 3, 5),
('Carbón Bituminoso', '2-3', '1.2-1.5 g/cm³', 'Roca sedimentaria orgánica, combustible fósil formado a partir de vegetación descompuesta. Color negro y fractura concoidea.', 3, 6),
('Chert', '7', '2.5-2.7 g/cm³', 'Roca sedimentaria silícea de grano muy fino, compuesta principalmente de cuarzo criptocristalino. Fractura concoidea.', 3, 7),
('Dolomía', '3.5-4', '2.8-2.9 g/cm³', 'Roca sedimentaria compuesta principalmente del mineral dolomita. Similar a la caliza pero menos reactiva con ácidos.', 3, 9);

-- Verificar conteo por categoría
SELECT 
    cr.Roca AS Categoria,
    COUNT(ir.Codigo_roca) AS Total_Rocas
FROM Informacion_roca ir
JOIN Category_rock cr ON ir.Categoria_roca = cr.Id_categoria
GROUP BY cr.Roca;

SELECT * FROM Informacion_roca;

-- Insertar 30 rocas adicionales en Informacion_roca
INSERT INTO Informacion_roca (Nombre_roca, Dureza, Densidad, Descripcion, Categoria_roca, Subcategoria_roca) VALUES 

-- ROCAS ÍGNEAS ADICIONALES (Categoria_roca = 1)
('Sienita', '6-6.5', '2.6-2.8 g/cm³', 'Roca ígnea intrusiva similar al granito pero con poco o nada de cuarzo. Compuesta principalmente de feldespato alcalino.', 1, 9),
('Granodiorita', '6-7', '2.67-2.78 g/cm³', 'Roca intrusiva intermedia entre granito y diorita. Contiene cuarzo, plagioclasa y feldespato potásico.', 1, 10),
('Peridotita', '5.5-6', '3.0-3.4 g/cm³', 'Roca ígnea ultramáfica rica en olivino y piroxeno. Constituye la mayor parte del manto terrestre.', 1, 11),
('Kimberlita', '5-6', '2.8-3.0 g/cm³', 'Roca ígnea ultramáfica que a menudo contiene diamantes. Forma chimeneas volcánicas profundas.', 1, 12),
('Anortosita', '6-6.5', '2.7-2.9 g/cm³', 'Roca ígnea compuesta principalmente de plagioclasa cálcica. Común en las tierras altas lunares.', 1, 13),
('Pegmatita', '6-7', '2.6-2.8 g/cm³', 'Roca ígnea de grano extremadamente grueso, formada en las últimas etapas de cristalización magmática.', 1, 14),
('Dacita', '6-7', '2.5-2.8 g/cm³', 'Roca volcánica intermedia entre andesita y riolita. Compuesta de plagioclasa, cuarzo y biotita.', 1, 15),
('Traquita', '6-6.5', '2.5-2.7 g/cm³', 'Roca volcánica equivalente a la sienita. Textura porfídica con fenocristales de feldespato alcalino.', 1, 16),
('Escoria Volcánica', '5-6', '1.5-2.0 g/cm³', 'Roca volcánica vesicular de color oscuro, similar a la piedra pómez pero más densa y de color oscuro.', 1, 17),
('Toba Volcánica', '4-5', '1.8-2.2 g/cm³', 'Roca piroclástica consolidada formada por cenizas, lapilli y fragmentos volcánicos cementados.', 1, 18),

-- ROCAS METAMÓRFICAS ADICIONALES (Categoria_roca = 2)
('Migmatita', '6-7', '2.6-2.9 g/cm³', 'Roca mixta entre metamórfica e ígnea, muestra bandas claras (de composición granítica) y oscuras.', 2, 13),
('Eclogita', '6-7', '3.3-3.5 g/cm³', 'Roca metamórfica de alta presión formada por granate y piroxeno. Densidad muy alta.', 2, 10),
('Hornfels', '5-6', '2.8-3.0 g/cm³', 'Roca de metamorfismo de contacto, de grano fino y textura masiva. No presenta foliación.', 2, 14),
('Skarn', '5-6', '2.9-3.2 g/cm³', 'Roca metamórfica formada en contactos entre intrusiones ígneas y rocas carbonatadas. Contiene minerales de mena.', 2, 15),
('Talcoesquisto', '1-2', '2.7-2.8 g/cm³', 'Roca metamórfica rica en talco, muy blanda y de tacto jabonoso. La más blanda de la escala de Mohs.', 2, 17),
('Cloritoesquisto', '2-3', '2.6-2.9 g/cm³', 'Roca metamórfica rica en clorita, de color verde y textura esquistosa bien desarrollada.', 2, 18),
('Granulita', '6-7', '2.7-3.0 g/cm³', 'Roca metamórfica de alto grado formada en condiciones de alta temperatura y presión moderada.', 2, 19),
('Milomita', '4-5', '2.6-2.8 g/cm³', 'Roca metamórfica formada por deformación intensa, con textura cataclástica y grano muy fino.', 2, 20),
('Mylonita', '5-6', '2.7-2.9 g/cm³', 'Roca de falla de grano muy fino formada por deformación dúctil intensa en zonas de cizalla.', 2, 21),
('Blueschist', '5-6', '3.0-3.2 g/cm³', 'Roca metamórfica de alta presión y baja temperatura, caracterizada por el color azul de la glaucofana.', 2, 22),

-- ROCAS SEDIMENTARIAS ADICIONALES (Categoria_roca = 3)
('Argilita', '2-3', '2.4-2.7 g/cm³', 'Roca sedimentaria lutítica compactada y endurecida, más consolidada que la arcilla pero sin esquistosidad.', 3, 12),
('Limolita', '3-4', '2.4-2.7 g/cm³', 'Roca sedimentaria compuesta predominantemente de partículas de limo, de grano más grueso que la arcilla.', 3, 13),
('Grauvaca', '5-6', '2.5-2.7 g/cm³', 'Arenisca impura con matriz arcillosa abundante, formada en ambientes turbidíticos de aguas profundas.', 3, 14),
('Anhidrita', '3-3.5', '2.9-3.0 g/cm³', 'Roca evaporítica compuesta de sulfato de calcio anhidro, más dura y densa que el yeso.', 3, 10),
('Halita', '2-2.5', '2.1-2.2 g/cm³', 'Roca sedimentaria evaporítica compuesta principalmente de sal de roca (cloruro de sodio).', 3, 11),
('Travertino', '3-4', '2.3-2.7 g/cm³', 'Roca sedimentaria carbonatada formada por precipitación química en aguas termales y manantiales.', 3, 18),
('Pedernal', '7', '2.5-2.7 g/cm³', 'Variedad de chert de color oscuro, conocido por su fractura concoidea y uso en herramientas prehistóricas.', 3, 20),
('Diatomita', '1-1.5', '0.4-0.9 g/cm³', 'Roca sedimentaria silícea muy ligera formada por caparazones de diatomeas. Muy porosa y absorbente.', 3, 21),
('Lignito', '1-2', '1.1-1.3 g/cm³', 'Carbón de rango intermedio entre turba y carbón bituminoso, color marrón y contenido energético moderado.', 3, 25),
('Antracita', '2.5-3', '1.4-1.8 g/cm³', 'Carbón de alto rango, brillante y con mayor contenido de carbono. El carbón más duro y de mayor poder calorífico.', 3, 26);


SELECT * FROM Tipo_mineral;
SELECT * FROM Yacimiento;
SELECT * FROM Coordenadas;
SELECT * FROM Category_rock;
SELECT * FROM Subcategory_rock;
SELECT * FROM Informacion_roca;
SELECT * FROM Zona_de_explotación;

DELETE FROM Zona_de_explotación;
-- Reiniciar el AUTO_INCREMENT a 1
ALTER TABLE Zona_de_explotación AUTO_INCREMENT = 1;

INSERT INTO Zona_de_explotación (Profundidad, Concentracion_mineral, Avance, Condiciones_geologicas, Codigo_yacimiento, Id_coordenada) VALUES
-- Escondida - Chile (Cobre)
('0-350m', '0.68% Cu, 0.06% Mo, 0.16 g/ton Au', 'Fase 8 en operación con extracción de óxidos', 'Pórfido cuprífero con alteración potásica intensa, vetillas de Cu-Mo', 1, 51),
('350-600m', '0.75% Cu, 0.07% Mo, 0.20 g/ton Au', 'Desarrollo de zona de sulfuros secundarios', 'Zona de enriquecimiento supergénico con crisocola y atacamita', 1, 52),

-- Chuquicamata - Chile (Cobre)
('0-800m', '0.54% Cu, 0.03% Mo, 0.11 g/ton Au', 'Tajo principal en fase de profundización', 'Pórfido cuprífero gigante con brechas hidrotermales', 2, 53),
('800-1200m', '0.82% Cu, 0.05% Mo, 0.24 g/ton Au', 'Preparación para minería subterránea con panel caving', 'Sulfuros primarios con bornita y calcopirita', 2, 54),

-- El Teniente - Chile (Cobre)
('1200-1700m', '0.89% Cu, 0.04% Mo, 0.14 g/ton Au', 'Operación con block caving en sector Colon', 'Sistema de vetillas y stockwork en pórfido andesítico', 3, 55),
('1700-2100m', '0.83% Cu, 0.03% Mo, 0.13 g/ton Au', 'Desarrollo de nuevos niveles de producción', 'Control estructural por sistema de fallas NNE', 3, 56),

-- Yanacocha - Perú (Oro)
('0-280m', '0.88 g/ton Au, 2.8 g/ton Ag', 'Lixiviación en pilas en zona Carachugo', 'Sistema epitermal de alta sulfuración en volcanitas terciarias', 5, 57),
('280-450m', '1.15 g/ton Au, 3.5 g/ton Ag', 'Extracción en zona Maqui Maqui', 'Domos dacíticos con alteración argílica avanzada', 5, 58),

-- Fresnillo - México (Plata)
('400-750m', '325 g/ton Ag, 0.9% Pb, 1.4% Zn', 'Minería por cut and fill en veta Saucito', 'Vetas epitermales en secuencia sedimentaria cretácica', 9, 59),
('750-950m', '295 g/ton Ag, 1.2% Pb, 1.6% Zn', 'Desarrollo de veta Pyramides', 'Estructuras de tensión con relleno de cuarzo-carbonato', 9, 60),

-- Carajás - Brasil (Hierro)
('0-180m', '66.8% Fe, 1.1% SiO2, 0.04% P', 'Extracción a tajo abierto con alto rendimiento', 'Formación ferrífera bandeada del Arcaico con hematita', 13, 71),
('180-350m', '63.5% Fe, 1.9% SiO2, 0.07% P', 'Preparación de nueva fase de minado', 'Itabiritos con laterización supergénica', 13, 72),

-- Cerrejón - Colombia (Carbón)
('0-45m', 'Carbón térmico 6400 kcal/kg, 9% cenizas', 'Corte Norte en operación con palas eléctricas', 'Secuencia sedimentaria paleocena con capas de carbón sub-bituminoso', 15, 61),
('45-100m', 'Carbón térmico 6150 kcal/kg, 11% cenizas', 'Preparación de nuevo corte con remoción de sobrecarga', 'Depósito deltaico con intercalaciones de areniscas', 15, 62),

-- Goro - Nueva Caledonia (Níquel)
('0-85m', '1.58% Ni, 0.14% Co, 44% Fe', 'Procesamiento hidrometalúrgico de lateritas', 'Perfil laterítico sobre peridotitas ultramáficas', 18, 63),
('85-160m', '1.72% Ni, 0.17% Co, 39% Fe', 'Extracción selectiva de garnierita', 'Zonas de saprolito con mineralización de silicatos', 18, 64),

-- Mir - Rusia (Diamantes)
('0-480m', '0.9 ct/ton, diamantes gem quality 28%', 'Tajo abierto en fase de transición', 'Chimenea kimberlítica con xenolitos del manto', 21, 65),
('480-900m', '1.6 ct/ton, diamantes gem quality 38%', 'Desarrollo de cámaras subterráneas', 'Brechas kimberlíticas con olivino macrocristal', 21, 66),

-- Salar de Atacama - Chile (Litio)
('0-40m', '1750 mg/L Li, 6.3% K, 0.07% B', 'Extracción de salmueras con sistema de pozas', 'Salar con costra halítica y acuíferos salinos', 36, 67),
('40-120m', '2050 mg/L Li, 6.9% K, 0.11% B', 'Perforación de pozos de producción', 'Secuencia sedimentaria con intercalaciones arcillo-salinas', 36, 68),

-- Carlin Trend - USA (Oro)
('180-420m', '1.75 g/ton Au, 2.3% As, 0.6% Sb', 'Minería subterránea por longhole stopping', 'Sistema Carlin-type en calizas silificadas', 6, 69),
('420-700m', '2.05 g/ton Au, 2.9% As, 0.65% Sb', 'Desarrollo de nuevos niveles', 'Control litológico en calizas ordovícicas', 6, 70),

-- Pueblo Viejo - República Dominicana (Oro)
('0-120m', '2.05 g/ton Au, 14 g/ton Ag', 'Lixiviación en pilas ROM', 'Sistema epitermal de alta sulfuración en andesitas', 8, 75),
('120-250m', '1.75 g/ton Au, 16 g/ton Ag', 'Minería selectiva en zonas estructurales', 'Vetas y stockworks con enargita y pirita', 8, 76),

-- Cobre Panama - Panamá (Cobre)
('0-300m', '0.48% Cu, 0.08 g/ton Au, 0.012% Mo', 'Extracción en botija con flota mecanizada', 'Pórfido cuprífero cenozoico con vetillas', 29, 73),
('300-500m', '0.55% Cu, 0.10 g/ton Au, 0.015% Mo', 'Desarrollo de zona Colina', 'Sistema hidrotermal con sobreimpresión de oro', 29, 74),

-- San Cristóbal - Bolivia (Zinc-Plata)
('0-65m', '4.35% Zn, 88 g/ton Ag, 0.85% Pb', 'Extracción a tajo abierto a gran escala', 'Depósito volcanogénico de tipo massive sulfide', 27, 79),
('65-125m', '3.95% Zn, 95 g/ton Ag, 0.92% Pb', 'Control geotécnico de taludes', 'Mineralización estratiforme en secuencia terciaria', 27, 80),

-- Greenbushes - Australia (Litio)
('0-95m', '2.89% Li2O, 125 ppm Ta2O5', 'Extracción con métodos convencionales', 'Pegmatita complex zoned con espodumeno', 37, 81),
('95-200m', '2.68% Li2O, 138 ppm Ta2O5', 'Desarrollo de nueva planta de concentración', 'Cuerpo pegmatítico con zonación interna', 37, 82);

SELECT * FROM Zona_de_explotación;

INSERT INTO Proposito_maquinaria (Nombre_maquina, Descripcion_maquina) VALUES
('Excavadora Hidráulica', 'Equipo para excavación y carga de material'),
('Cargador Frontal', 'Equipo para carga y transporte corto de material'),
('Volqueta', 'Vehículo para transporte de mineral y estéril'),
('Bulldozer', 'Equipo para empuje y nivelación de terreno'),
('Perforadora Rotativa', 'Equipo para perforación de pozos y voladuras'),
('Mototrailla', 'Equipo para corte, carga y transporte de suelo'),
('Compactador', 'Equipo para compactación de terraplenes'),
('Grúa Móvil', 'Equipo para izaje y movimientos de carga'),
('Camión Cisterna', 'Vehículo para suministro de agua y combustibles'),
('Road Header', 'Equipo para excavación mecánica en subterráneo'),
('LHD', 'Cargador para minería subterránea'),
('Jumbo de Perforación', 'Equipo para perforación en frentes subterráneos');

SELECT * FROM proposito_maquinaria;

-- Ahora insertamos la maquinaria pesada relacionada
INSERT INTO Maquinaria_pesada (Numero_serie, Marca, Modelo, Capacidad_operativa, Anio_fabricacion, Horas_de_uso, Consumo_combustible, Estado_operativo, Id_proposito) VALUES
-- Excavadoras Hidráulicas
('CAT-EX3600-001', 'Caterpillar', 'EX3600-7', 'Capacidad de balde: 22 m³, Peso: 360 ton', 2020, 12450, '180 L/h de diésel', 'En operacion', 1),
('KOM-PC8000-001', 'Komatsu', 'PC8000-11', 'Capacidad de balde: 42 m³, Peso: 750 ton', 2019, 18900, '450 L/h de diésel', 'Mantenimiento preventivo', 1),
('LIE-R9800-001', 'Liebherr', 'R 9800', 'Capacidad de balde: 45 m³, Peso: 800 ton', 2021, 8560, '480 L/h de diésel', 'En operacion', 1),

-- Cargadores Frontales
('CAT-993K-001', 'Caterpillar', '993K', 'Capacidad de balde: 18 m³, Carga útil: 36 ton', 2022, 5200, '95 L/h de diésel', 'En operacion', 2),
('KOM-WA900-001', 'Komatsu', 'WA900-8', 'Capacidad de balde: 16 m³, Carga útil: 32 ton', 2021, 7800, '88 L/h de diésel', 'Mantenimiento predictivo', 2),

-- Volquetas
('CAT-797F-001', 'Caterpillar', '797F', 'Capacidad: 400 ton, Potencia: 4000 HP', 2020, 15600, '788 L/h de diésel', 'En operacion', 3),
('BEL-AX60-001', 'Belaz', '75710', 'Capacidad: 450 ton, Potencia: 4660 HP', 2019, 23400, '850 L/h de diésel', 'Mantenimiento no programado', 3),
('CAT-793F-001', 'Caterpillar', '793F', 'Capacidad: 250 ton, Potencia: 2650 HP', 2021, 9800, '530 L/h de diésel', 'En tránsito', 3),

-- Bulldozers
('CAT-D11T-001', 'Caterpillar', 'D11T', 'Peso: 104 ton, Potencia: 850 HP', 2020, 13400, '210 L/h de diésel', 'En operacion', 4),
('KOM-D575A-001', 'Komatsu', 'D575A-3', 'Peso: 152 ton, Potencia: 1150 HP', 2018, 28700, '350 L/h de diésel', 'Revisión general', 4),

-- Perforadoras Rotativas
('ATL-DM45-001', 'Atlas Copco', 'DM45', 'Diámetro perforación: 115-165 mm, Profundidad: 30 m', 2022, 4200, '45 L/h de diésel', 'En operacion', 5),
('SAN-DP1500-001', 'Sandvik', 'DE712', 'Diámetro perforación: 127-200 mm, Profundidad: 45 m', 2021, 6800, '60 L/h de diésel', 'Mantenimiento preventivo', 5),

-- Mototraillas
('CAT-657G-001', 'Caterpillar', '657G', 'Capacidad: 40 m³, Potencia: 635 HP', 2019, 15600, '190 L/h de diésel', 'En espera de partes', 6),

-- Compactadores
('BOM-BC672-001', 'Bomag', 'BC672', 'Peso: 25 ton, Ancho rodillo: 2.1 m', 2022, 3200, '28 L/h de diésel', 'En operacion', 7),

-- Grúas Móviles
('LIE-LTM1500-001', 'Liebherr', 'LTM 1500', 'Capacidad izaje: 500 ton, Altura: 180 m', 2020, 2400, '35 L/h de diésel', 'En inspección', 8),

-- Camiones Cisterna
('KEN-841D-001', 'Kenworth', 'T800', 'Capacidad cisterna: 30,000 L', 2021, 8900, '65 L/h de diésel', 'En operacion', 9),

-- Road Headers
('SAN-MH620-001', 'Sandvik', 'MH620', 'Ancho corte: 6.2 m, Altura: 4.5 m', 2022, 2100, '120 L/h de diésel', 'En operacion', 10),

-- LHDs (Load Haul Dump)
('CAT-R2900G-001', 'Caterpillar', 'R2900G', 'Capacidad: 18 ton, Potencia: 336 kW', 2021, 12400, '55 L/h de diésel', 'Parada administrativa', 11),
('SAN-LH621-001', 'Sandvik', 'LH621', 'Capacidad: 21 ton, Potencia: 410 kW', 2020, 15600, '62 L/h de diésel', 'En operacion', 11),

-- Jumbos de Perforación
('ATL-Boom-001', 'Atlas Copco', 'Boomer S2', '2 brazos, Alcance: 10.7 m', 2022, 3800, '40 L/h de diésel', 'En operacion', 12),
('SAN-DX800-001', 'Sandvik', 'DX800', '3 brazos, Alcance: 12.5 m', 2021, 5200, '48 L/h de diésel', 'Mantenimiento predictivo', 12),

-- Equipos adicionales para completar variedad
('CAT-349F-001', 'Caterpillar', '349F', 'Capacidad de balde: 2.5 m³, Peso: 50 ton', 2023, 1200, '42 L/h de diésel', 'En operacion', 1),
('VOL-A60H-001', 'Volvo', 'A60H', 'Capacidad de balde: 28 ton, Carga útil: 55 ton', 2022, 4500, '78 L/h de diésel', 'En operacion', 2),
('CAT-785D-001', 'Caterpillar', '785D', 'Capacidad: 150 ton, Potencia: 1790 HP', 2020, 18700, '380 L/h de diésel', 'Mantenimiento preventivo', 3),
('CAT-D10T-001', 'Caterpillar', 'D10T', 'Peso: 72 ton, Potencia: 700 HP', 2021, 9800, '165 L/h de diésel', 'En operacion', 4);

SELECT * FROM maquinaria_pesada;

SELECT Codigo_maquina FROM maquinaria_pesada;
SELECT * FROM Maquinaria_pesada ORDER BY Codigo_maquina DESC;

INSERT INTO Ubicacion_maquinaria (Codigo_maquina, Codigo_yacimiento, Codigo_zona_exp, Fecha_ubicacion) VALUES
-- Equipos en Escondida, Chile (Cobre)
(1, 1, 1, '2024-01-15'), (2, 1, 1, '2024-01-15'), (3, 1, 2, '2024-01-16'),
(7, 1, 1, '2024-01-16'), (10, 1, 2, '2024-01-17'),

-- Equipos en Yanacocha, Perú (Oro)
(4, 5, 7, '2024-02-01'), (5, 5, 8, '2024-02-02'), (8, 5, 7, '2024-02-03'),
(11, 5, 8, '2024-02-03'), (14, 5, 7, '2024-02-04'),

-- Equipos en Carajás, Brasil (Hierro)
(6, 13, 11, '2024-03-10'), (9, 13, 12, '2024-03-11'), (12, 13, 11, '2024-03-12'),
(15, 13, 12, '2024-03-12'), (18, 13, 11, '2024-03-13'),

-- Equipos en Cerrejón, Colombia (Carbón)
(13, 15, 13, '2024-04-05'), (16, 15, 14, '2024-04-06'), (19, 15, 13, '2024-04-07'),
(22, 15, 14, '2024-04-07'), (25, 15, 13, '2024-04-08'),

-- Equipos en Salar de Atacama, Chile (Litio)
(17, 36, 17, '2024-05-20'), (20, 36, 18, '2024-05-21'), (23, 36, 17, '2024-05-22'),
(25, 36, 18, '2024-05-22'), (14, 36, 17, '2024-05-23'),

-- Equipos diversos en otros yacimientos
(21, 8, 19, '2024-06-10'), (24, 29, 23, '2024-06-11'), (15, 27, 25, '2024-06-12'),
(10, 37, 27, '2024-06-13'), (11, 6, 21, '2024-06-14');

SELECT * FROM ubicacion_maquinaria;
ALTER TABLE Ubicacion_maquinaria AUTO_INCREMENT = 1;

INSERT INTO Cargo_empresarial (Nombre_cargo, Nivel_jerarquico, Area_laboral) VALUES
-- Alta Dirección (High Management)
('Vicepresidente de Operaciones', 'Alta Dirección', 'Operaciones'),
('Vicepresidente de Proyectos', 'Alta Dirección', 'Proyectos'),
('Vicepresidente de Finanzas', 'Alta Dirección', 'Finanzas'),
('Vicepresidente de Comercialización', 'Alta Dirección', 'Comercial'),
('Vicepresidente de Gestión de Personas', 'Alta Dirección', 'Recursos Humanos'),
('Gerente General de División', 'Alta Dirección', 'Gestión'),
('Vicepresidente de Asuntos Corporativos y Sustentabilidad', 'Alta Dirección', 'Sustentabilidad'),
('Vicepresidente Legal', 'Alta Dirección', 'Legal'),
('Auditor General', 'Alta Dirección', 'Auditoría'),
('Ingeniero Geólogo', 'Alta Dirección', 'Ingeniería'),
('Geólogo', 'Alta Dirección', 'Ingeniería'),
('Ingeniero de Minas','Alta Dirección', 'Ingeniería'),


-- Mando Medio (Middle Management)
('Gerente de Mina', 'Mando Medio', 'Operaciones'),
('Gerente de Planta de Procesamiento', 'Mando Medio', 'Procesos'),
('Gerente de Mantenimiento', 'Mando Medio', 'Mantenimiento'),
('Gerente de Servicios Técnicos', 'Mando Medio', 'Técnica'),
('Superintendente de Planificación Minera', 'Mando Medio', 'Planificación'),
('Jefe de Turno', 'Mando Medio', 'Operaciones'),
('Jefe de Geología', 'Mando Medio', 'Geología'),
('Jefe de Seguridad y Salud Ocupacional', 'Mando Medio', 'Seguridad'),
('Jefe de Medio Ambiente', 'Mando Medio', 'Medio Ambiente'),

-- Supervisión (Supervision)
('Supervisor de Operaciones Mineras', 'Supervisión', 'Operaciones'),
('Supervisor de Mantenimiento Mecánico', 'Supervisión', 'Mantenimiento'),
('Supervisor de Mantenimiento Eléctrico', 'Supervisión', 'Mantenimiento'),
('Supervisor de Procesos', 'Supervisión', 'Procesos'),
('Supervisor de Seguridad', 'Supervisión', 'Seguridad'),
('Supervisor de Geotecnia', 'Supervisión', 'Geotecnia'),
('Supervisor de Ventilación', 'Supervisión', 'Ventilación'),
('Supervisor de Servicios de Campamento', 'Supervisión', 'Servicios'),

-- Inspectores (Inspectors)
('Inspector de Calidad de Mineral', 'Inspector', 'Calidad'),
('Inspector de Seguridad Minera', 'Inspector', 'Seguridad'),
('Inspector de Medio Ambiente', 'Inspector', 'Medio Ambiente'),
('Inspector de Equipos Pesados', 'Inspector', 'Mantenimiento'),
('Inspector de Estructuras', 'Inspector', 'Infraestructura'),
('Inspector de Prevención de Riesgos', 'Inspector', 'Seguridad'),

-- Técnicos (Technicians)
('Técnico en Minería', 'Técnico', 'Operaciones'),
('Técnico en Geología', 'Técnico', 'Geología'),
('Técnico en Explosivos', 'Técnico', 'Operaciones'),
('Técnico en Mantenimiento Mecánico', 'Técnico', 'Mantenimiento'),
('Técnico en Mantenimiento Eléctrico', 'Técnico', 'Mantenimiento'),
('Técnico en Instrumentación', 'Técnico', 'Mantenimiento'),
('Técnico en Procesos Mineralúrgicos', 'Técnico', 'Procesos'),
('Técnico en Laboratorio Químico', 'Técnico', 'Laboratorio'),
('Técnico en Medio Ambiente', 'Técnico', 'Medio Ambiente'),
('Técnico en Sistemas', 'Técnico', 'TI'),

-- Operativos (Operational)
('Operador de Cargador Frontal', 'Operativo', 'Operaciones'),
('Operador de Excavadora Hidráulica', 'Operativo', 'Operaciones'),
('Operador de Camión Minero', 'Operativo', 'Operaciones'),
('Operador de Bulldozer', 'Operativo', 'Operaciones'),
('Operador de Perforadora', 'Operativo', 'Operaciones'),
('Operador de Sala de Control', 'Operativo', 'Procesos'),
('Ayudante de Mantenimiento', 'Operativo', 'Mantenimiento'),
('Conductor de Servicios Generales', 'Operativo', 'Servicios');

SELECT * FROM cargo_empresarial;

INSERT INTO Especialidad_minera (Nombre_especialidad, Categoria, Descripcion) VALUES
-- Operaciones Mineras
('Operación de Equipos de Carga', 'Operaciones Mineras', 'Especialización en operación segura y eficiente de cargadores frontales, excavadoras hidráulicas y equipos de carga en minas a cielo abierto y subterráneas. Incluye técnicas de carga, optimización de ciclos y manejo de diferentes tipos de material.'),
('Operación de Equipos de Acarreo', 'Operaciones Mineras', 'Especialidad en operación de camiones mineros de alto tonelaje, sistemas de transporte continuo y optimización de rutas de acarreo. Enfocado en eficiencia de combustible y productividad.'),
('Operación de Equipos de Perforación', 'Operaciones Mineras', 'Especialización en perforación rotativa y de producción, manejo de equipos de perforación superficial y subterránea, optimización de parámetros de perforación y voladura.'),
('Minería Subterránea', 'Operaciones Mineras', 'Especialidad en métodos de explotación subterránea como block caving, cut and fill, open stoping. Manejo de ventilación, fortificación y seguridad en minas subterráneas.'),
('Minería a Cielo Abierto', 'Operaciones Mineras', 'Especialización en planificación y operación de minas a tajo abierto, diseño de taludes, secuencia de minado y optimización de operaciones superficiales.'),

-- Geología y Exploración
('Geología Estructural', 'Geología y Exploración', 'Especialidad en análisis de estructuras geológicas, fallas, pliegues y su influencia en la distribución de mineralización. Crucial para exploración y desarrollo minero.'),
('Geología Económica', 'Geología y Exploración', 'Especialización en evaluación de depósitos minerales, modelos geológicos, estimación de recursos y reservas. Enfoque en caracterización de yacimientos.'),
('Geoestadística', 'Geología y Exploración', 'Especialidad en aplicación de métodos estadísticos para estimación de recursos, variografía, kriging y evaluación de incertidumbre en depósitos minerales.'),
('Geoquímica Exploratoria', 'Geología y Exploración', 'Especialización en técnicas de exploración geoquímica, anomalías primarias y secundarias, interpretación de datos geoquímicos para descubrimiento de yacimientos.'),
('Geotecnia Minera', 'Geología y Exploración', 'Especialidad en mecánica de rocas, estabilidad de taludes, diseño de excavaciones y soporte de rocas. Fundamental para seguridad operacional.'),

-- Mantenimiento
('Mantenimiento de Equipos Pesados', 'Mantenimiento', 'Especialización en mantenimiento correctivo, preventivo y predictivo de equipos mineros como excavadoras, camiones, cargadores. Enfoque en disponibilidad y confiabilidad.'),
('Mantenimiento Predictivo', 'Mantenimiento', 'Especialidad en técnicas avanzadas de monitoreo de condición: análisis de vibraciones, termografía, análisis de aceites y gestión basada en condición.'),
('Mantenimiento Eléctrico de Potencia', 'Mantenimiento', 'Especialización en sistemas eléctricos de alta y media tensión, subestaciones, motores de alta potencia y distribución eléctrica en operaciones mineras.'),
('Hidráulica de Equipos Mineros', 'Mantenimiento', 'Especialidad en sistemas hidráulicos de equipos pesados, diagnóstico de fallas, reparación de bombas, motores y cilindros hidráulicos.'),
('Instrumentación y Control', 'Mantenimiento', 'Especialización en sistemas de control automatizado, PLC, SCADA, instrumentación de procesos y sistemas de monitoreo en tiempo real.'),

-- Ingeniería de Minas
('Planificación Minera', 'Ingeniería de Minas', 'Especialidad en diseño de minas, secuenciamiento de producción, optimización de pit final y planificación estratégica de operaciones mineras.'),
('Ventilación de Minas', 'Ingeniería de Minas', 'Especialización en diseño de sistemas de ventilación subterránea, control de calidad del aire, gestión de gases y polvo en operaciones mineras.'),
('Diseño de Voladuras', 'Ingeniería de Minas', 'Especialidad en diseño de mallas de perforación, selección de explosivos, optimización de fragmentación y control de vibraciones.'),
('Gestión de Relaves', 'Ingeniería de Minas', 'Especialización en diseño, operación y cierre de depósitos de relaves, gestión de aguas y estabilidad geotécnica de tranques.'),
('Economía Minera', 'Ingeniería de Minas', 'Especialidad en evaluación económica de proyectos, análisis de costos, valor presente neto y toma de decisiones de inversión minera.'),

-- Procesos Metalúrgicos
('Conminución de Minerales', 'Procesos Metalúrgicos', 'Especialización en procesos de chancado y molienda, optimización de circuitos, control de tamaño de partícula y eficiencia energética.'),
('Flotación de Minerales', 'Procesos Metalúrgicos', 'Especialidad en procesos de concentración por flotación, selección de reactivos, cinética de flotación y recuperación de metales valiosos.'),
('Lixiviación de Metales', 'Procesos Metalúrgicos', 'Especialización en procesos hidrometalúrgicos, lixiviación en pilas y tanques, recuperación de cobre, oro y otros metales mediante métodos químicos.'),
('Fundición y Refinación', 'Procesos Metalúrgicos', 'Especialidad en procesos pirometalúrgicos, operación de hornos, refinación electrolítica y producción de metales de alta pureza.'),
('Control de Procesos', 'Procesos Metalúrgicos', 'Especialización en automatización de plantas concentradoras, control avanzado de procesos y optimización de operaciones metalúrgicas.'),

-- Seguridad Industrial
('Gestión de Riesgos Mineros', 'Seguridad Industrial', 'Especialidad en identificación, evaluación y control de riesgos críticos en operaciones mineras: atrapamientos, caídas, incendios y otros peligros.'),
('Higiene Ocupacional', 'Seguridad Industrial', 'Especialización en monitoreo de agentes físicos, químicos y biológicos, control de exposición a ruido, polvo, gases y otros contaminantes.'),
('Rescate Minero', 'Seguridad Industrial', 'Especialidad en técnicas de rescate en espacios confinados, primeros auxilios avanzados y respuesta a emergencias en ambientes mineros.'),
('Investigación de Incidentes', 'Seguridad Industrial', 'Especialización en metodologías de investigación de accidentes, análisis de causas raíces y desarrollo de medidas correctivas.'),
('Gestión de Contratistas', 'Seguridad Industrial', 'Especialidad en supervisión y control de seguridad de empresas contratistas, cumplimiento de estándares y coordinación de actividades simultáneas.'),

-- Medio Ambiente
('Gestión de Aguas Mineras', 'Medio Ambiente', 'Especialización en tratamiento de aguas de mina, control de drenaje ácido de roca, recirculación de aguas y cumplimiento normativo de descargas.'),
('Manejo de Residuos Mineros', 'Medio Ambiente', 'Especialidad en gestión integral de residuos sólidos y peligrosos, disposición de relaves y escorias, y manejo de productos químicos.'),
('Rehabilitación de Sitios', 'Medio Ambiente', 'Especialización en planes de cierre de minas, revegetación, estabilización de taludes y recuperación de áreas impactadas por la minería.'),
('Monitoreo Ambiental', 'Medio Ambiente', 'Especialidad en diseño de redes de monitoreo de calidad de aire, agua y suelo, interpretación de datos ambientales y reportes regulatorios.'),
('Gestión de Emisiones', 'Medio Ambiente', 'Especialización en control de emisiones atmosféricas, gestión de material particulado y cumplimiento de estándares de calidad del aire.'),

-- Logística y Soporte
('Gestión de Cadena de Suministro', 'Logística y Soporte', 'Especialidad en abastecimiento de insumos críticos, gestión de inventarios, logística de repuestos y optimización de costos de suministro.'),
('Logística de Transporte', 'Logística y Soporte', 'Especialización en transporte de concentrados y productos mineros, gestión de puertos y coordinación de embarques internacionales.'),
('Gestión de Campamentos', 'Logística y Soporte', 'Especialidad en administración de campamentos mineros, servicios de alimentación, alojamiento y soporte logístico a personal en sitios remotos.'),
('Comunicaciones Mineras', 'Logística y Soporte', 'Especialización en sistemas de comunicación en minas subterráneas y superficiales, radiofrecuencia y tecnologías de comunicación críticas.'),
('Gestión Energética', 'Logística y Soporte', 'Especialidad en optimización del consumo energético, contratos de suministro eléctrico y eficiencia energética en operaciones mineras.');

SELECT * FROM especialidad_minera;

INSERT INTO Empleados (Nombre, Apellido, Tipo_id, Numero_id, Fecha_nacimiento, Direccion, Telefono, Id_cargo, Id_especialidad, Certificaciones, Turno_asignado, Fecha_contratacion) VALUES
-- Alta Dirección
('Carlos', 'Rodríguez', 'Cédula de ciudadanía', '12345678', '1975-03-15', 'Av. Los Mineros 123, Antofagasta, Chile', '+56 9 1234 5678', 1, 25, 'MBA en Gestión Minera; Certificación en Dirección de Operaciones Mineras; Inglés Avanzado', '8am a 5pm', '2015-06-01'),
('Ana', 'Gutiérrez', 'Cédula de extranjería', '87654321', '1978-07-22', 'Calle Minería 456, Santiago, Chile', '+56 9 2345 6789', 2, 26, 'PMI Project Management; Certificación en Gestión de Proyectos Mineros; Portugués Intermedio', '8am a 5pm', '2018-03-15'),

-- Mando Medio - Operaciones
('Miguel', 'Torres', 'Cédula de ciudadanía', '23456789', '1980-11-30', 'Pasaje Escondida 789, Calama, Chile', '+56 9 3456 7890', 10, 1, 'Certificación Operador Maquinaria Pesada; Curso Avanzado Seguridad Minera; First Aid Certified', '6am a 3pm', '2012-08-20'),
('Elena', 'Mendoza', 'Cédula de ciudadanía', '34567890', '1982-05-14', 'Av. Cobre 234, Antofagasta, Chile', '+56 9 4567 8901', 11, 5, 'Ingeniería Metalúrgica; Certificación en Procesos de Concentración; ISO 9001 Auditor', '8am a 5pm', '2016-11-10'),

-- Supervisión - Mantenimiento
('Roberto', 'Silva', 'Cédula de ciudadanía', '45678901', '1985-09-08', 'Calle Mantenimiento 567, Calama, Chile', '+56 9 5678 9012', 19, 11, 'Certificación Mantenimiento Predictivo; Hidráulica Avanzada; Soldadura Certificada', '2pm a 10pm', '2014-04-25'),
('Laura', 'Hernández', 'Cédula de ciudadanía', '56789012', '1983-12-03', 'Av. Eléctrica 890, Antofagasta, Chile', '+56 9 6789 0123', 20, 13, 'Certificación Electricista Industrial; PLC Programming; Seguridad Eléctrica', '8am a 5pm', '2017-09-18'),

-- Inspectores
('Diego', 'Castillo', 'Cédula de ciudadanía', '67890123', '1987-02-18', 'Pasaje Seguridad 123, Calama, Chile', '+56 9 7890 1234', 24, 31, 'Inspector de Seguridad Minera Certificado; NEBOSH; Investigación de Incidentes', '6am a 3pm', '2019-01-15'),
('Patricia', 'Rojas', 'Cédula de ciudadanía', '78901234', '1986-07-25', 'Av. Medio Ambiente 456, Antofagasta, Chile', '+56 9 8901 2345', 25, 36, 'Certificación Ambiental Minera; ISO 14001; Monitoreo de Calidad de Aguas', '8am a 5pm', '2018-07-22'),

-- Técnicos - Geología
('Javier', 'Fuentes', 'Cédula de ciudadanía', '89012345', '1990-04-12', 'Calle Geólogos 789, Calama, Chile', '+56 9 9012 3456', 28, 6, 'Técnico en Geología; Muestreo de Minerales; Software Micromine', '6am a 3pm', '2020-03-10'),
('Camila', 'Vargas', 'Cédula de ciudadanía', '90123456', '1991-08-29', 'Av. Exploración 234, Antofagasta, Chile', '+56 9 0123 4567', 29, 7, 'Geoestadística Aplicada; Certificación en Modelamiento de Yacimientos', '8am a 5pm', '2021-06-15'),

-- Técnicos - Mantenimiento
('Andrés', 'Paredes', 'Cédula de ciudadanía', '11223344', '1988-01-17', 'Pasaje Mecánica 567, Calama, Chile', '+56 9 1122 3344', 30, 12, 'Mecánico de Equipos Pesados Certificado; Hidráulica Industrial; CAT ET Training', '7pm a 5am', '2016-11-30'),
('Gabriela', 'Morales', 'Cédula de ciudadanía', '22334455', '1989-06-05', 'Av. Instrumentación 890, Antofagasta, Chile', '+56 9 2233 4455', 31, 14, 'Técnico en Instrumentación; Certificación en Sistemas SCADA; PLC Allen Bradley', '2pm a 10pm', '2019-04-20'),

-- Operativos - Equipos
('Luis', 'Cortés', 'Cédula de ciudadanía', '33445566', '1992-03-22', 'Calle Operadores 123, Calama, Chile', '+56 9 3344 5566', 35, 1, 'Operador Excavadora CAT Certificado; Curso Avanzado de Carga; Seguridad en Operaciones', '6am a 3pm', '2022-01-08'),
('Fernando', 'Ríos', 'Cédula de ciudadanía', '44556677', '1993-11-11', 'Av. Camiones 456, Antofagasta, Chile', '+56 9 4455 6677', 36, 2, 'Operador Camión 797F Certificado; Conducción Defensiva; Manejo de Cargas', '7pm a 5am', '2021-09-12'),
('Ricardo', 'Mora', 'Cédula de ciudadanía', '55667788', '1990-09-14', 'Pasaje Perforación 789, Calama, Chile', '+56 9 5566 7788', 37, 3, 'Operador Perforadora Atlas Copco; Certificación en Voladuras; Seguridad en Perforación', '2pm a 10pm', '2018-11-25'),

-- Operativos - Procesos
('Sofía', 'Jiménez', 'Cédula de ciudadanía', '66778899', '1994-05-30', 'Av. Procesos 234, Antofagasta, Chile', '+56 9 6677 8899', 38, 21, 'Operador de Sala de Control; Certificación en Procesos de Flotación; Control de Calidad', '12m a 8pm', '2023-02-14'),
('Marco', 'Delgado', 'Cédula de ciudadanía', '77889900', '1991-12-08', 'Calle Mantenimiento 567, Calama, Chile', '+56 9 7788 9900', 39, 11, 'Ayudante de Mantenimiento Mecánico; Soldadura Básica; Seguridad en Taller', '6am a 3pm', '2022-07-01'),

-- Especialistas en Seguridad
('Alejandro', 'Navarro', 'Cédula de ciudadanía', '88990011', '1984-04-19', 'Av. Seguridad 890, Antofagasta, Chile', '+56 9 8899 0011', 26, 31, 'Técnico en Prevención de Riesgos; Certificación NCH 2728; Rescate Minero', '8am a 5pm', '2015-10-30'),
('Valentina', 'Castro', 'Cédula de ciudadanía', '99001122', '1987-10-27', 'Pasaje Higiene 123, Calama, Chile', '+56 9 9900 1122', 27, 32, 'Higienista Ocupacional; Monitoreo de Agentes Químicos; Certificación en Ergonomía', '8am a 5pm', '2019-08-15'),

-- Logística y Soporte
('Daniel', 'Ortega', 'Cédula de ciudadanía', '10111213', '1983-03-05', 'Av. Logística 456, Antofagasta, Chile', '+56 9 1011 1213', 32, 37, 'Gestión de Cadena de Suministro; Certificación en Compras; Inglés Intermedio', '8am a 5pm', '2017-05-22'),
('Isabel', 'Peña', 'Cédula de ciudadanía', '12131415', '1986-08-12', 'Calle Campamento 789, Calama, Chile', '+56 9 1213 1415', 33, 39, 'Gestión de Servicios de Campamento; Certificación en Alimentación Colectiva; Primeros Auxilios', '8am a 5pm', '2018-12-10'),

-- Especialistas en Medio Ambiente
('Raúl', 'Miranda', 'Cédula de ciudadanía', '13141516', '1989-01-25', 'Av. Ambiental 234, Antofagasta, Chile', '+56 9 1314 1516', 34, 36, 'Técnico en Medio Ambiente; Monitoreo de Calidad de Aire; Certificación en Residuos Peligrosos', '8am a 5pm', '2020-09-05'),

-- Operativos Especializados
('Héctor', 'Salazar', 'Cédula de ciudadanía', '14151617', '1995-07-08', 'Pasaje LHD 567, Calama, Chile', '+56 9 1415 1617', 35, 4, 'Operador LHD Certificado; Minería Subterránea; Ventilación de Minas', '9pm a 6am', '2023-04-18'),
('Natalia', 'Bustos', 'Cédula de ciudadanía', '15161718', '1993-02-14', 'Av. Metalurgia 890, Antofagasta, Chile', '+56 9 1516 1718', 31, 22, 'Técnico en Procesos Metalúrgicos; Análisis Químico; Control de Calidad de Concentrados', '12m a 8pm', '2021-11-30'),

-- Supervisores de Turno
('Oscar', 'López', 'Cédula de ciudadanía', '16171819', '1981-06-20', 'Calle Supervisores 123, Calama, Chile', '+56 9 1617 1819', 16, 1, 'Supervisor de Turno Certificado; Liderazgo en Operaciones; Gestión de Personal', '7pm a 5am', '2013-07-15'),
('Carmen', 'Díaz', 'Cédula de ciudadanía', '17181920', '1980-04-03', 'Av. Turno 456, Antofagasta, Chile', '+56 9 1718 1920', 16, 5, 'Supervisora de Procesos; Certificación en Control de Calidad; Resolución de Conflictos', '2pm a 10pm', '2014-02-28'),

-- Geólogo Estructural Senior
('Alonso', 'Vega', 'Cédula de ciudadanía', '36373839', '1980-08-14', 'Av. Fallas Geológicas 234, Calama, Chile', '+56 9 3637 3839', 17, 6, 'PhD en Geología Estructural; Mapeo de Fallas Regionales; Análisis de Deformación; Software Move; Interpretación Sísmica', '8am a 5pm', '2011-05-20'),

-- Hidrogeólogo Especialista
('Beatriz', 'Ríos', 'Cédula de ciudadanía', '37383940', '1984-03-22', 'Calle Acuíferos 567, Antofagasta, Chile', '+56 9 3738 3940', 17, 8, 'MSc en Hidrogeología; Modelamiento de Flujo de Aguas Subterráneas; Evaluación de Drenaje Ácido; QGIS Avanzado; Monitoreo de Niveles Freáticos', '8am a 5pm', '2016-09-12'),

-- Geofísico Explorador
('César', 'Magnet', 'Cédula de extranjería', 'XF3849506', '1979-11-30', 'Pasaje Geofísica 890, Calama, Chile', '+56 9 3849 5060', 17, 7, 'Geofísica Aplicada a la Exploración; Interpretación de Datos Magnéticos y Gravimétricos; Tomografía de Resistividad; Procesamiento de Datos Sísmica 3D', '8am a 5pm', '2013-02-18'),

-- Geoestadístico y Modelador de Yacimientos
('Diana', 'Krige', 'Cédula de ciudadanía', '39405162', '1987-07-08', 'Av. Modelamiento 123, Antofagasta, Chile', '+56 9 3940 5162', 17, 7, 'MSc en Geoestadística; Variografía Avanzada; Kriging Indicator; Simulación Estocástica; Software Vulcan y Surpac; Validación de Modelos de Bloque', '8am a 5pm', '2019-11-05'),

-- Especialistas en Voladuras
('Rodrigo', 'Cáceres', 'Cédula de ciudadanía', '20212223', '1985-06-17', 'Pasaje Explosivos 234, Calama, Chile', '+56 9 2021 2223', 19, 18, 'Ingeniero de Voladuras Certificado; Manejo de Explosivos; Análisis de Vibraciones', '2pm a 10pm', '2016-08-30'),
('Gabriel', 'Maldonado', 'Cédula de ciudadanía', '21222324', '1987-04-05', 'Av. Voladura 567, Antofagasta, Chile', '+56 9 2122 2324', 37, 18, 'Operador de Perforación; Diseño de Mallas; Seguridad con Explosivos', '7pm a 5am', '2018-12-11'),

-- Especialistas en Ventilación
('Martín', 'Reyes', 'Cédula de ciudadanía', '22232425', '1983-12-19', 'Calle Ventilación 123, Calama, Chile', '+56 9 2223 2425', 22, 17, 'Ingeniero de Ventilación Minera; Diseño de Sistemas de Aire; Certificación en Quality Air', '8am a 5pm', '2015-09-08'),
('Claudia', 'Pizarro', 'Cédula de ciudadanía', '23242526', '1986-08-22', 'Av. Aire 456, Antofagasta, Chile', '+56 9 2324 2526', 27, 17, 'Técnico en Ventilación; Monitoreo de Gases; Mantenimiento de Ventiladores', '12m a 8pm', '2020-02-25'),

-- Especialistas en Relaves
('Esteban', 'Quiroga', 'Cédula de ciudadanía', '24252627', '1979-03-14', 'Pasaje Relaves 789, Calama, Chile', '+56 9 2425 2627', 14, 19, 'Ingeniero Geotécnico; Diseño de Tranques de Relave; Estabilidad de Taludes', '8am a 5pm', '2012-11-05'),
('Verónica', 'Tapia', 'Cédula de ciudadanía', '25262728', '1984-07-30', 'Av. Medio Ambiente 234, Antofagasta, Chile', '+56 9 2526 2728', 25, 19, 'Gestión de Relaves; Monitoreo de Aguas; Certificación Ambiental', '8am a 5pm', '2017-06-18'),

-- Operadores Especializados
('Francisco', 'Zúñiga', 'Cédula de ciudadanía', '26272829', '1994-01-08', 'Calle Operadores 567, Calama, Chile', '+56 9 2627 2829', 35, 2, 'Operador Camión 793F; Conducción en Pendientes; Mantenimiento Básico', '9pm a 6am', '2023-03-12'),
('Mónica', 'Aravena', 'Cédula de ciudadanía', '27282930', '1992-10-15', 'Av. Cargadores 890, Antofagasta, Chile', '+56 9 2728 2930', 35, 1, 'Operadora Cargador Frontal; Optimización de Ciclos; Seguridad en Carga', '6am a 3pm', '2021-10-20'),

-- Especialistas en Procesos Metalúrgicos
('Humberto', 'Gallardo', 'Cédula de ciudadanía', '28293031', '1981-05-27', 'Pasaje Metalurgia 123, Calama, Chile', '+56 9 2829 3031', 11, 22, 'Ingeniero Metalurgista; Flotación de Sulfuros; Optimización de Reactivos', '8am a 5pm', '2014-04-15'),
('Carolina', 'Sepúlveda', 'Cédula de ciudadanía', '29303132', '1988-02-03', 'Av. Procesos 456, Antofagasta, Chile', '+56 9 2930 3132', 31, 23, 'Técnico en Lixiviación; Control de PH; Operación de Pilas', '2pm a 10pm', '2019-11-28'),

-- Especialistas en Mantenimiento Predictivo
('Pablo', 'Contreras', 'Cédula de ciudadanía', '30313233', '1986-09-11', 'Calle Predictivo 789, Calama, Chile', '+56 9 3031 3233', 20, 12, 'Técnico en Vibraciones; Termografía Nivel II; Análisis de Aceites', '8am a 5pm', '2018-07-22'),
('Daniela', 'Vergara', 'Cédula de ciudadanía', '31323334', '1990-12-25', 'Av. Monitoreo 234, Antofagasta, Chile', '+56 9 3132 3334', 30, 12, 'Operadora de Monitoreo de Condición; Análisis de Datos; Reportes de Mantenimiento', '12m a 8pm', '2022-01-30'),

-- Especialistas en Logística
('Mauricio', 'Barrera', 'Cédula de ciudadanía', '32333435', '1982-08-08', 'Pasaje Logística 567, Calama, Chile', '+56 9 3233 3435', 32, 38, 'Gestión de Transporte; Coordinación de Flotas; Logística Internacional', '8am a 5pm', '2016-03-17'),
('Antonia', 'Carrasco', 'Cédula de ciudadanía', '33343536', '1987-04-18', 'Av. Suministros 890, Antofagasta, Chile', '+56 9 3334 3536', 32, 37, 'Gestión de Inventarios; Compras Estratégicas; Negociación con Proveedores', '8am a 5pm', '2019-09-05'),

-- Especialistas en Rescate Minero
('Felipe', 'Salinas', 'Cédula de ciudadanía', '34353637', '1985-11-02', 'Calle Rescate 123, Calama, Chile', '+56 9 3435 3637', 27, 33, 'Técnico en Rescate Minero; Primeros Auxilios Avanzados; Espacios Confinados', '8am a 5pm', '2017-12-10'),
('Paula', 'Moya', 'Cédula de ciudadanía', '35363738', '1989-06-20', 'Av. Emergencias 456, Antofagasta, Chile', '+56 9 3536 3738', 24, 33, 'Coordinadora de Emergencias; Planes de Contingencia; Simulacros de Rescate', '8am a 5pm', '2020-08-22');

SELECT * FROM empleados;


ALTER TABLE Empleados AUTO_INCREMENT = 1;

TRUNCATE TABLE empleados;
DELETE FROM empleados;

INSERT INTO Equipo_seguridad (Nombre_equipo, Categoria_equipo, Descripcion, Fecha_adquisicion) VALUES
-- Protección para cabeza
('Casco de seguridad minero V-Gard', 'Protección para cabeza', 'Casco de polietileno de alta densidad con suspensión de 6 puntos, resistente a impactos y productos químicos', '2024-01-15'),
('Casco con arnés de barbilla', 'Protección para cabeza', 'Casco de seguridad con arnés de barbilla ajustable para trabajos en altura', '2024-02-20'),
('Casco clase E eléctrico', 'Protección para cabeza', 'Casco dieléctrico para protección contra descargas eléctricas hasta 20.000 voltios', '2024-03-10'),

-- Protección respiratoria
('Respirador de media cara N95', 'Protección respiratoria', 'Respirador desechable con filtro N95 para partículas y polvo mineral', '2024-01-22'),
('Máscara completa con filtro P100', 'Protección respiratoria', 'Máscara facial completa con filtro de partículas P100 para polvo de sílice', '2024-02-28'),
('Equipo de respiración autónomo ERA', 'Protección respiratoria', 'Equipo autónomo para escape en atmósferas peligrosas, duración 15 minutos', '2024-03-15'),

-- Protección auditiva
('Orejeras electrónicas', 'Protección auditiva', 'Orejeras con amplificación de sonidos seguros y bloqueo de ruidos peligrosos', '2024-01-18'),
('Tapones auditivos espuma', 'Protección auditiva', 'Tapones de espuma con NRR 33 dB, desechables', '2024-02-25'),
('Orejeras con arnés trasnucal', 'Protección auditiva', 'Orejeras de copa con NRR 28 dB y arnés de diadema trasnucal', '2024-03-12'),

-- Protección ocular y facial
('Gafas de seguridad anti-empañante', 'Protección ocular y/o facial', 'Gafas de protección con ventilación indirecta y tratamiento anti-empañante', '2024-01-30'),
('Careta facial para soldadura', 'Protección ocular y/o facial', 'Careta de soldador con filtro automático oscureciente, grado de protección 13', '2024-02-14'),
('Pantalla facial completa', 'Protección ocular y/o facial', 'Pantalla de policarbonato para protección contra impactos y salpicaduras', '2024-03-20'),

-- Ropa de protección
('Overol ignífugo', 'Ropa de protección', 'Overol de material ignífugo para protección contra chispas y calor radiante', '2024-01-25'),
('Chaleco reflectivo clase 3', 'Ropa de protección', 'Chaleco de alta visibilidad con cinta reflectiva 360 grados', '2024-02-16'),
('Traje químico Tychem', 'Ropa de protección', 'Traje de protección química para manejo de reactivos mineros', '2024-03-18'),

-- Protección de las manos
('Guantes de cuero para soldador', 'Protección de las manos', 'Guantes de cuero de vaqueta con puño largo para protección térmica', '2024-01-28'),
('Guantes anticorte nivel 5', 'Protección de las manos', 'Guantes con fibra de alta tenacidad para protección contra cortes', '2024-02-22'),
('Guantes dieléctricos clase 00', 'Protección de las manos', 'Guantes de goma para protección eléctrica hasta 500 voltios', '2024-03-25'),

-- Protección de los pies
('Botas de seguridad punta compuesta', 'Protección de los pies', 'Botas con puntera de material compuesto, resistentes a hidrocarburos', '2024-01-20'),
('Botas dieléctricas', 'Protección de los pies', 'Botas de goma para protección contra riesgos eléctricos', '2024-02-18'),
('Botas con plantilla antiperforación', 'Protección de los pies', 'Botas con plantilla de acero para protección contra perforación', '2024-03-22'),

-- Protección contra caídas
('Arnés de cuerpo completo', 'Protección contra caídas', 'Arnés de 5 puntos con anillos en D dorsal y frontales', '2024-01-17'),
('Línea de vida retráctil', 'Protección contra caídas', 'Dispositivo retráctil de 20 metros con bloqueo instantáneo', '2024-02-24'),
('Eslinga de posicionamiento', 'Protección contra caídas', 'Eslinga ajustable para trabajos en altura con punto de anclaje', '2024-03-28'),

-- Otros equipos esenciales
('Kit de primeros auxilios nivel 3', 'Otros equipos esenciales', 'Kit completo para primeros auxilios en ambiente minero', '2024-01-31'),
('Extintor ABC 10 lbs', 'Otros equipos esenciales', 'Extintor polvo químico para fuegos clase A, B y C', '2024-02-26'),
('Dosímetro personal de ruido', 'Otros equipos esenciales', 'Dosímetro para medición de exposición personal a ruido', '2024-03-30');

SELECT * FROM equipo_seguridad;

INSERT INTO Empleado_equipo (Codigo_empleado, Codigo_equipo, Fecha_asignacion, Estado_asignacion) VALUES
-- Asignaciones para empleados 1-10
(1, 1, '2024-04-01', 'En perfecto estado'),
(1, 4, '2024-04-01', 'En perfecto estado'),
(1, 10, '2024-04-01', 'En perfecto estado'),
(1, 16, '2024-04-01', 'En perfecto estado'),
(1, 19, '2024-04-01', 'En perfecto estado'),

(2, 2, '2024-04-02', 'En perfecto estado'),
(2, 5, '2024-04-02', 'En perfecto estado'),
(2, 11, '2024-04-02', 'En perfecto estado'),
(2, 17, '2024-04-02', 'En perfecto estado'),
(2, 20, '2024-04-02', 'En perfecto estado'),

(3, 3, '2024-04-03', 'En perfecto estado'),
(3, 6, '2024-04-03', 'En perfecto estado'),
(3, 12, '2024-04-03', 'En perfecto estado'),
(3, 18, '2024-04-03', 'En perfecto estado'),
(3, 21, '2024-04-03', 'En perfecto estado'),

-- Asignaciones para empleados 4-6 con algunos equipos en mantenimiento
(4, 1, '2024-04-04', 'En mantenimiento'),
(4, 7, '2024-04-04', 'En perfecto estado'),
(4, 13, '2024-04-04', 'En perfecto estado'),
(4, 22, '2024-04-04', 'En perfecto estado'),
(4, 25, '2024-04-04', 'En perfecto estado'),

(5, 2, '2024-04-05', 'En perfecto estado'),
(5, 8, '2024-04-05', 'En condiciones deficientes'),
(5, 14, '2024-04-05', 'En perfecto estado'),
(5, 23, '2024-04-05', 'En perfecto estado'),
(5, 26, '2024-04-05', 'En perfecto estado'),

(6, 3, '2024-04-06', 'En perfecto estado'),
(6, 9, '2024-04-06', 'En perfecto estado'),
(6, 15, '2024-04-06', 'En espera'),
(6, 24, '2024-04-06', 'En perfecto estado'),
(6, 27, '2024-04-06', 'En perfecto estado'),

-- Asignaciones para empleados 7-10 con diversos estados
(7, 4, '2024-04-07', 'En perfecto estado'),
(7, 10, '2024-04-07', 'En perfecto estado'),
(7, 16, '2024-04-07', 'En condiciones deficientes'),
(7, 19, '2024-04-07', 'En perfecto estado'),
(7, 22, '2024-04-07', 'En perfecto estado'),

(8, 5, '2024-04-08', 'En perfecto estado'),
(8, 11, '2024-04-08', 'En mantenimiento'),
(8, 17, '2024-04-08', 'En perfecto estado'),
(8, 20, '2024-04-08', 'En perfecto estado'),
(8, 9, '2024-04-08', 'En perfecto estado'),

(9, 6, '2024-04-09', 'En perfecto estado'),
(9, 12, '2024-04-09', 'En perfecto estado'),
(9, 18, '2024-04-09', 'En perfecto estado'),
(9, 21, '2024-04-09', 'En espera'),
(9, 3, '2024-04-09', 'En perfecto estado'),

(10, 1, '2024-04-10', 'En perfecto estado'),
(10, 7, '2024-04-10', 'En perfecto estado'),
(10, 13, '2024-04-10', 'En perfecto estado'),
(10, 22, '2024-04-10', 'En condiciones deficientes'),
(10, 25, '2024-04-10', 'En perfecto estado'),

-- Asignaciones adicionales para equipos compartidos
(11, 2, '2024-04-11', 'En perfecto estado'),
(11, 8, '2024-04-11', 'En perfecto estado'),
(12, 3, '2024-04-11', 'En perfecto estado'),
(12, 9, '2024-04-11', 'En perfecto estado'),
(13, 4, '2024-04-12', 'En mantenimiento'),
(13, 10, '2024-04-12', 'En perfecto estado'),
(14, 5, '2024-04-12', 'En perfecto estado'),
(14, 11, '2024-04-12', 'En perfecto estado'),
(15, 6, '2024-04-13', 'En perfecto estado'),
(15, 12, '2024-04-13', 'En condiciones deficientes');

SELECT * FROM empleado_equipo;

SELECT * FROM empleados;

INSERT INTO Voladuras (Fecha_planificacion, Hora_planificacion, Codigo_zona_exp, Tipo_explosivo, Cantidad_explosivo, Codigo_empleado, Radio_seguro, Voladura_especifica, Resultado) VALUES
-- Escondida - Zonas 1-2 (Rodrigo Cáceres - Especialista en Voladuras)
('2024-01-10', '14:30:00', 1, 'ANFO', '15,000 kg de ANFO, 500 detonadores no eléctricos', 43, '800 metros', 'De producción', 'Voladura exitosa con fragmentación óptima para chancado primario. Producción de 120,000 toneladas de mineral con 0.68% Cu. Vibración medida: 8.5 mm/s, dentro de límites permitidos.'),
('2024-01-17', '15:00:00', 2, 'Emulsiones', '12,500 kg de emulsión sensitizada, 400 detonadores electrónicos', 43, '750 metros', 'Controlada', 'Voladura controlada para protección de taludes. Fragmentación uniforme, mínima proyección de rocas. Vibración controlada a 6.2 mm/s.'),
('2024-01-24', '14:45:00', 1, 'ANFO', '18,000 kg de ANFO, 600 detonadores no eléctricos', 43, '850 metros', 'A cielo abierto', 'Gran voladura de producción en tajo abierto. Fragmentación excelente para palas eléctricas. Producción estimada: 150,000 toneladas.'),

-- Yanacocha - Zonas 7-8 (Gabriel Maldonado - Operador Perforación)
('2024-02-05', '13:15:00', 7, 'Hidrogeles', '8,000 kg de hidrogel, 300 detonadores no eléctricos', 44, '600 metros', 'De producción', 'Voladura en zona de óxidos. Fragmentación fina ideal para lixiviación. Recuperación de oro estimada en 85%. Vibración: 7.1 mm/s.'),
('2024-02-12', '13:30:00', 8, 'Emulsiones', '6,500 kg de emulsión, 250 detonadores electrónicos', 44, '550 metros', 'Controlada', 'Voladura cerca de instalaciones. Control estricto de vibraciones (5.8 mm/s). Fragmentación adecuada para cargadores frontales.'),

-- Carajás - Zonas 11-12 (Miguel Torres - Gerente de Mina)
('2024-03-15', '16:00:00', 11, 'ANFO', '25,000 kg de ANFO, 800 detonadores no eléctricos', 33, '1000 metros', 'En banco', 'Voladura masiva en banco de hierro. Fragmentación gruesa para mineral de alta ley (66% Fe). Producción: 200,000 toneladas.'),
('2024-03-22', '16:15:00', 12, 'Emulsiones', '20,000 kg de emulsión, 700 detonadores', 33, '950 metros', 'De producción', 'Voladura en zona de itabiritos. Fragmentación controlada para optimizar proceso de beneficio. Vibración: 9.2 mm/s.'),

-- Cerrejón - Zonas 13-14 (Luis Cortés - Operador Excavadora)
('2024-04-08', '11:00:00', 13, 'ANFO', '10,000 kg de ANFO, 350 detonadores', 45, '700 metros', 'De desmonte', 'Voladura de sobrecarga para acceso a capas de carbón. Fragmentación excelente para remoción con draglines.'),
('2024-04-15', '11:20:00', 14, 'Emulsiones', '8,500 kg de emulsión, 300 detonadores', 45, '650 metros', 'A cielo abierto', 'Voladura en zona de carbón térmico. Minimización de finos para mantener calidad del carbón (6400 kcal/kg).'),

-- Salar de Atacama - Zonas 17-18 (Operadores especializados)
('2024-05-25', '10:30:00', 17, 'Agente de baja energía', '2,000 kg de agente de baja energía, 100 detonadores', 45, '400 metros', 'Controlada', 'Voladura para construcción de pozas de evaporación. Vibración mínima (3.5 mm/s) para no afectar infraestructura existente.'),
('2024-06-01', '10:45:00', 18, 'Agente de baja energía', '1,800 kg de agente de baja energía, 90 detonadores', 9, '380 metros', 'De producción', 'Voladura para ampliación de canaletas de salmuera. Resultado según especificaciones de ingeniería.'),

-- Turnos nocturnos (Francisco Zúñiga - Operador Camión)
('2024-01-12', '02:00:00', 1, 'ANFO', '12,000 kg de ANFO, 450 detonadores', 7, '780 metros', 'De micro o milisegundos', 'Voladura nocturna con secuencia de milisegundos. Fragmentación mejorada para operación de camiones. Producción nocturna: 80,000 toneladas.'),
('2024-01-26', '01:30:00', 2, 'Emulsiones', '10,500 kg de emulsión, 380 detonadores', 27, '720 metros', 'Simultánea', 'Voladura simultánea en múltiples frentes. Eficiencia operativa mejorada para turno noche.'),

-- Escondida - Operaciones continuas
('2024-02-14', '14:00:00', 1, 'ANFO', '16,500 kg de ANFO, 550 detonadores', 43, '820 metros', 'De producción', 'Voladura estándar de producción. Fragmentación P80 de 15 cm, ideal para chancado. Vibración: 8.8 mm/s.'),
('2024-02-28', '14:20:00', 2, 'Emulsiones', '14,000 kg de emulsión, 480 detonadores', 43, '770 metros', 'Controlada', 'Voladura cerca de líneas de conducción. Control estricto cumplido. Vibración máxima: 6.5 mm/s.'),

-- Yanacocha - Optimización de procesos
('2024-03-07', '13:45:00', 7, 'Hidrogeles', '7,200 kg de hidrogel, 280 detonadores', 44, '580 metros', 'De producción', 'Voladura en zona de sulfuros. Fragmentación ajustada para molienda. Recuperación mejorada de oro.'),
('2024-03-21', '13:50:00', 8, 'Emulsiones', '6,800 kg de emulsión, 260 detonadores', 44, '560 metros', 'Diferencial', 'Voladura diferencial para maximizar recuperación en vetas estrechas. Excelente selectividad.'),

-- Carajás - Alta producción
('2024-04-11', '15:45:00', 11, 'ANFO', '22,000 kg de ANFO, 750 detonadores', 33, '980 metros', 'En banco', 'Voladura en banco de 15 metros. Fragmentación ideal para palas eléctricas. Producción: 180,000 toneladas de mineral.'),
('2024-04-25', '15:30:00', 12, 'Emulsiones', '18,500 kg de emulsión, 650 detonadores', 33, '920 metros', 'De producción', 'Voladura en zona de hematita compacta. Requirió mayor energía específica. Resultado satisfactorio.'),

-- Cerrejón - Operaciones de carbón
('2024-05-09', '11:10:00', 13, 'ANFO', '9,500 kg de ANFO, 320 detonadores', 45, '680 metros', 'De desmonte', 'Voladura de sobrecarga en área nueva. Fragmentación uniforme para equipos de acarreo.'),
('2024-05-23', '11:05:00', 14, 'Emulsiones', '8,200 kg de emulsión, 290 detonadores', 45, '630 metros', 'A cielo abierto', 'Voladura en capa de carbón. Cuidado especial para no pulverizar el carbón. Calidad mantenida.'),

-- Salar de Atacama - Proyectos especiales
('2024-06-13', '10:35:00', 17, 'Agente de baja energía', '1,900 kg de agente de baja energía, 95 detonadores', 5, '390 metros', 'Controlada', 'Voladura para mantenimiento de pozas. Precisión excelente. Vibración: 3.2 mm/s.'),
('2024-06-27', '10:40:00', 18, 'Agente de baja energía', '1,750 kg de agente de baja energía, 85 detonadores', 2, '370 metros', 'De producción', 'Voladura para nueva infraestructura de bombeo. Cumplimiento total de especificaciones.'),

-- Operaciones especializadas y de mantenimiento
('2024-01-19', '09:00:00', 3, 'Dinamita', '500 kg de dinamita, 50 detonadores', 43, '300 metros', 'De amortiguación', 'Voladura de amortiguación para mejorar perfil de taludes. Resultado geotécnico excelente.'),
('2024-02-02', '08:30:00', 4, 'Emulsiones', '3,000 kg de emulsión, 120 detonadores', 44, '450 metros', 'De barrido', 'Voladura de barrido para limpieza de piso de mina. Mejoró condiciones de operación para equipos.'),

-- Voladuras subterráneas (Héctor Salazar - Operador LHD)
('2024-03-14', '22:00:00', 5, 'Emulsiones', '2,500 kg de emulsión, 100 detonadores', 5, '350 metros', 'Subterránea', 'Voladura en frente subterráneo. Avance de 4.5 metros. Fragmentación ideal para LHD.'),
('2024-03-28', '21:45:00', 6, 'Hidrogeles', '2,200 kg de hidrogel, 90 detonadores', 25, '320 metros', 'De cámara', 'Voladura en cámara de mineral. Producción de 8,000 toneladas. Recuperación mejorada por método selectivo.'),

-- Voladuras de alta precisión
('2024-04-18', '14:10:00', 1, 'Emulsiones', '11,000 kg de emulsión, 420 detonadores', 43, '730 metros', 'De micro o milisegundos', 'Voladura de precisión con retardos de 25 ms. Fragmentación mejorada en 15% respecto a voladuras convencionales.'),
('2024-05-02', '13:55:00', 7, 'Hidrogeles', '6,000 kg de hidrogel, 240 detonadores', 44, '520 metros', 'Diferencial', 'Voladura diferencial para separación de materiales. Selectividad excelente en zona de transición óxido-sulfuro.'),

-- Operaciones de gran escala
('2024-05-30', '16:20:00', 11, 'ANFO', '28,000 kg de ANFO, 900 detonadores', 33, '1100 metros', 'En banco', 'Una de las mayores voladuras del trimestre. Producción de 250,000 toneladas de mineral de hierro.'),
('2024-06-20', '15:50:00', 12, 'Emulsiones', '23,000 kg de emulsión, 780 detonadores', 33, '1050 metros', 'Simultánea', 'Voladura simultánea en tres bancos. Eficiencia operativa máxima. Tiempo de ciclo optimizado.'),

-- Voladuras para infraestructura
('2024-01-26', '10:00:00', 17, 'Dinamita', '800 kg de dinamita, 60 detonadores', 28, '280 metros', 'Controlada', 'Voladura para construcción de caminos internos. Precisión en perfil de vía.'),
('2024-02-23', '09:30:00', 18, 'Agente de baja energía', '1,200 kg de agente de baja energía, 70 detonadores', 29, '330 metros', 'De producción', 'Voladura para ampliación de plataformas de trabajo. Superficie nivelada según especificaciones.'),

-- Voladuras de emergencia y ajustes
('2024-03-08', '12:00:00', 2, 'Emulsiones', '4,500 kg de emulsión, 180 detonadores', 43, '500 metros', 'De barrido', 'Voladura de emergencia para remoción de material colgado en taludes. Seguridad restaurada.'),
('2024-04-05', '11:45:00', 8, 'Hidrogeles', '3,800 kg de hidrogel, 150 detonadores', 44, '480 metros', 'De amortiguación', 'Voladura de amortiguación para estabilización de paredes en zona de lixiviación.'),

-- Voladuras experimentales y optimización
('2024-05-17', '14:50:00', 1, 'ANFO', '13,500 kg de ANFO, 520 detonadores', 43, '760 metros', 'De micro o milisegundos', 'Voladura experimental con nuevo patrón de perforación. Reducción de 12% en costo por tonelada.'),
('2024-06-07', '13:40:00', 7, 'Emulsiones', '5,500 kg de emulsión, 220 detonadores', 44, '540 metros', 'Diferencial', 'Voladura con diseño diferencial mejorado. Incremento del 8% en recuperación de oro.'),

-- Operaciones finales del período
('2024-06-28', '16:10:00', 11, 'ANFO', '20,000 kg de ANFO, 680 detonadores', 33, '960 metros', 'De producción', 'Voladura final del semestre. Producción acumulada del área: 2.5 millones de toneladas.'),
('2024-06-29', '15:20:00', 12, 'Emulsiones', '17,000 kg de emulsión, 620 detonadores', 33, '910 metros', 'En banco', 'Voladura de cierre de mes. Fragmentación consistente con especificaciones de planta.'),

-- Voladuras para mantenimiento mayor
('2024-01-31', '08:00:00', 13, 'Dinamita', '1,500 kg de dinamita, 80 detonadores', 45, '350 metros', 'De barrido', 'Voladura para limpieza de área de chancado primario. Tiempo de mantenimiento reducido en 4 horas.'),
('2024-02-29', '07:45:00', 14, 'Agente de baja energía', '2,100 kg de agente de baja energía, 110 detonadores', 45, '400 metros', 'Controlada', 'Voladura controlada cerca de cintas transportadoras. Operación segura y efectiva.'),

-- Voladuras de alta complejidad técnica
('2024-03-29', '23:00:00', 5, 'Emulsiones', '1,800 kg de emulsión, 75 detonadores', 30, '300 metros', 'Subterránea', 'Voladura en chimenea de ventilación. Avance vertical de 3.8 metros. Ventilación mejorada en sector.'),
('2024-04-26', '22:30:00', 6, 'Hidrogeles', '2,000 kg de hidrogel, 85 detonadores', 40, '310 metros', 'De cámara', 'Voladura en cámara de almacenamiento. Espacio creado según dimensiones de diseño.'),

-- Voladuras para proyectos de expansión
('2024-05-31', '10:15:00', 17, 'Agente de baja energía', '1,600 kg de agente de baja energía, 88 detonadores', 19, '360 metros', 'De producción', 'Voladura para nueva planta de bombeo. Excavación según planos de ingeniería.'),
('2024-06-30', '10:25:00', 18, 'Dinamita', '950 kg de dinamita, 65 detonadores', 39, '290 metros', 'Controlada', 'Voladura final de expansión de infraestructura. Proyecto completado dentro del cronograma.');


SELECT * FROM voladuras;

ALTER TABLE Voladuras AUTO_INCREMENT = 1;

TRUNCATE TABLE Voladuras;
DELETE FROM Voladuras;

SELECT * FROM yacimiento;
SELECT * FROM Zona_de_explotación;

INSERT INTO Lote (Fecha_creacion, Codigo_zona_exp, Codigo_yacimiento) VALUES
('2024-01-05', 1, 1),
('2024-01-12', 1, 1),
('2024-01-19', 2, 1),
('2024-01-26', 2, 1),
('2024-02-02', 1, 1),
('2024-02-09', 2, 1),

('2024-02-01', 7, 5),
('2024-02-08', 7, 5),
('2024-02-15', 8, 5),
('2024-02-22', 8, 5),
('2024-02-29', 7, 5),

('2024-03-10', 11, 13),
('2024-03-17', 11, 13),
('2024-03-24', 12, 13),
('2024-03-31', 12, 13),
('2024-04-07', 11, 13),
('2024-04-14', 12, 13),

('2024-04-01', 13, 15),
('2024-04-08', 13, 15),
('2024-04-15', 14, 15),
('2024-04-22', 14, 15),
('2024-04-29', 13, 15),

('2024-05-20', 17, 36),
('2024-05-27', 17, 36),
('2024-06-03', 18, 36),
('2024-06-10', 18, 36),
('2024-06-17', 17, 36),

('2024-01-20', 23, 29),
('2024-01-27', 23, 29),
('2024-02-03', 24, 29),
('2024-02-10', 24, 29),

('2024-03-05', 25, 27),
('2024-03-12', 25, 27),
('2024-03-19', 26, 27),
('2024-03-26', 26, 27),

('2024-02-18', 19, 8),
('2024-02-25', 19, 8),
('2024-03-03', 20, 8),
('2024-03-10', 20, 8),

('2024-04-18', 21, 6),
('2024-04-25', 21, 6),
('2024-05-02', 22, 6),
('2024-05-09', 22, 6),

('2024-01-08', 3, 4),
('2024-01-15', 3, 4),
('2024-01-22', 4, 4),
('2024-01-29', 4, 4),
('2024-02-05', 3, 4),
('2024-02-12', 4, 4),

('2024-01-25', 5, 3),
('2024-02-01', 5, 3),
('2024-02-08', 6, 3),
('2024-02-15', 6, 3),
('2024-02-22', 5, 3),
('2024-02-29', 6, 3),

('2024-01-18', 23, 2),
('2024-01-25', 23, 2),
('2024-02-01', 24, 2),
('2024-02-08', 24, 2),
('2024-02-15', 23, 2),

('2024-02-14', 19, 9),
('2024-02-21', 19, 9),
('2024-02-28', 20, 9),
('2024-03-06', 20, 9),
('2024-03-13', 19, 9),

('2024-03-12', 3, 14),
('2024-03-19', 3, 14),
('2024-03-26', 4, 14),
('2024-04-02', 4, 14),
('2024-04-09', 3, 14),

('2024-04-18', 13, 18),
('2024-04-25', 13, 18),
('2024-05-02', 14, 18),
('2024-05-09', 14, 18),

('2024-05-15', 25, 21),
('2024-05-22', 25, 21),
('2024-05-29', 26, 21),
('2024-06-05', 26, 21),

('2024-05-25', 11, 37),
('2024-06-01', 11, 37),
('2024-06-08', 12, 37),
('2024-06-15', 12, 37),

('2024-04-22', 9, 7),
('2024-04-29', 9, 7),
('2024-05-06', 10, 7),
('2024-05-13', 10, 7);



INSERT INTO Extraccion_diaria (Fecha, Turno, Codigo_zona_exp, Cantidad_toneladas, Concentracion_mineral, Codigo_maquina, Codigo_empleado, Hora_inicio, Hora_fin, Observaciones, Codigo_lote) VALUES
-- Escondida - Lotes 1-6 (Cobre)
('2024-01-10', '06:00:00', 1, 12500.5, '0.68% Cu, 0.06% Mo, 0.16 g/ton Au', 1, 33, '06:00:00', '14:30:00', 'Extracción normal en zona norte. Fragmentación óptima post-voladura. Buen rendimiento de equipo.', 1),
('2024-01-10', '14:00:00', 1, 11800.2, '0.67% Cu, 0.05% Mo, 0.15 g/ton Au', 7, 45, '14:00:00', '22:00:00', 'Continuación extracción turno tarde. Ligera llovizna sin afectar operaciones.', 1),
('2024-01-17', '06:00:00', 2, 13200.8, '0.75% Cu, 0.07% Mo, 0.20 g/ton Au', 3, 33, '06:00:00', '14:15:00', 'Extracción en zona enriquecida. Mayor productividad por mejor fragmentación.', 3),
('2024-01-24', '06:00:00', 1, 14200.3, '0.69% Cu, 0.06% Mo, 0.17 g/ton Au', 1, 33, '06:00:00', '14:45:00', 'Récord de producción diaria. Condiciones climáticas óptimas.', 5),

-- Yanacocha - Lotes 7-11 (Oro)
('2024-02-05', '06:00:00', 7, 8500.7, '0.95 g/ton Au, 2.8 g/ton Ag', 4, 44, '06:00:00', '14:00:00', 'Extracción en zona Carachugo. Mineralización visible en vetas.', 7),
('2024-02-05', '14:00:00', 7, 8200.4, '0.93 g/ton Au, 2.7 g/ton Ag', 5, 35, '14:00:00', '22:00:00', 'Turno noche con iluminación adecuada. Estabilidad de taludes verificada.', 7),
('2024-02-12', '06:00:00', 8, 7800.6, '1.15 g/ton Au, 3.5 g/ton Ag', 4, 44, '06:00:00', '14:30:00', 'Extracción en Maqui Maqui. Mayor ley de oro en zona central.', 9),

-- Carajás - Lotes 12-17 (Hierro)
('2024-03-15', '06:00:00', 11, 18500.2, '66.8% Fe, 1.1% SiO2, 0.04% P', 6, 33, '06:00:00', '15:00:00', 'Extracción masiva de hematita. Alta densidad del mineral.', 12),
('2024-03-15', '15:00:00', 11, 17600.9, '66.5% Fe, 1.2% SiO2, 0.05% P', 9, 37, '15:00:00', '23:00:00', 'Continuación operaciones nocturnas. Rendimiento consistente.', 12),
('2024-03-22', '06:00:00', 12, 16200.4, '63.5% Fe, 1.9% SiO2, 0.07% P', 6, 33, '06:00:00', '14:45:00', 'Extracción en zona de itabiritos. Mayor contenido de sílice.', 14),

-- Cerrejón - Lotes 18-22 (Carbón)
('2024-04-08', '06:00:00', 13, 11200.8, 'Carbón térmico 6400 kcal/kg, 9% cenizas', 13, 45, '06:00:00', '14:00:00', 'Extracción capa principal de carbón. Baja humedad del material.', 18),
('2024-04-08', '14:00:00', 13, 10800.3, 'Carbón térmico 6380 kcal/kg, 9.5% cenizas', 16, 38, '14:00:00', '22:00:00', 'Operación nocturna con control de polvo activado.', 18),
('2024-04-15', '06:00:00', 14, 9800.7, 'Carbón térmico 6150 kcal/kg, 11% cenizas', 13, 45, '06:00:00', '14:20:00', 'Extracción en zona sur. Mayor contenido de cenizas.', 20),

-- Salar de Atacama - Lotes 23-27 (Litio)
('2024-05-25', '06:00:00', 17, 4500.2, 'Salmueras 1750 mg/L Li, 6.3% K, 0.07% B', 17, 29, '06:00:00', '14:00:00', 'Bombeo de salmueras desde pozo principal. Flujo constante.', 23),
('2024-05-25', '14:00:00', 17, 4200.6, 'Salmueras 1730 mg/L Li, 6.2% K, 0.07% B', 20, 36, '14:00:00', '22:00:00', 'Turno tarde con mantenimiento preventivo incluido.', 23),
('2024-06-01', '06:00:00', 18, 4800.9, 'Salmueras 2050 mg/L Li, 6.9% K, 0.11% B', 17, 29, '06:00:00', '14:30:00', 'Extracción desde pozos profundos. Mayor concentración de litio.', 25),

-- Cobre Panama - Lotes 28-31 (Cobre)
('2024-01-20', '06:00:00', 23, 11500.4, '0.48% Cu, 0.08 g/ton Au, 0.012% Mo', 21, 33, '06:00:00', '14:15:00', 'Extracción en zona Botija. Condiciones húmedas por lluvia.', 28),
('2024-01-27', '06:00:00', 23, 12200.7, '0.49% Cu, 0.09 g/ton Au, 0.013% Mo', 24, 45, '06:00:00', '14:30:00', 'Mejoría en productividad. Secuencia de minado optimizada.', 29),

-- San Cristóbal - Lotes 32-35 (Zinc-Plata)
('2024-03-05', '06:00:00', 25, 9200.3, '4.35% Zn, 88 g/ton Ag, 0.85% Pb', 25, 45, '06:00:00', '14:00:00', 'Extracción en tajo abierto. Mineralización masiva visible.', 32),
('2024-03-05', '14:00:00', 25, 8900.8, '4.30% Zn, 86 g/ton Ag, 0.83% Pb', 25, 37, '14:00:00', '22:00:00', 'Operación nocturna con iluminación de alta intensidad.', 32),

-- Pueblo Viejo - Lotes 36-39 (Oro)
('2024-02-18', '06:00:00', 19, 7600.5, '2.05 g/ton Au, 14 g/ton Ag', 17, 44, '06:00:00', '14:00:00', 'Extracción en Monte Negro. Alto contenido de sulfuros.', 36),
('2024-02-25', '06:00:00', 19, 7800.2, '2.10 g/ton Au, 15 g/ton Ag', 18, 35, '06:00:00', '14:15:00', 'Incremento en ley de oro. Zona de alta productividad.', 37),

-- Carlin Trend - Lotes 40-43 (Oro)
('2024-04-18', '06:00:00', 21, 6800.7, '1.75 g/ton Au, 2.3% As, 0.6% Sb', 19, 44, '06:00:00', '14:00:00', 'Extracción en Carlin East. Mineralización diseminada fina.', 40),
('2024-04-25', '06:00:00', 21, 7200.4, '1.80 g/ton Au, 2.4% As, 0.65% Sb', 20, 33, '06:00:00', '14:30:00', 'Mejor fragmentación post-voladura. Incremento productividad.', 41),

-- Collahuasi - Lotes 44-49 (Cobre)
('2024-01-08', '06:00:00', 3, 13800.6, '0.78% Cu, 0.03% Mo, 0.08 g/ton Au', 2, 33, '06:00:00', '14:45:00', 'Extracción en Rosario. Gran voladura reciente.', 44),
('2024-01-15', '06:00:00', 3, 14200.9, '0.79% Cu, 0.04% Mo, 0.09 g/ton Au', 3, 45, '06:00:00', '15:00:00', 'Récord de producción en Collahuasi. Condiciones óptimas.', 45),

-- El Teniente - Lotes 50-55 (Cobre Subterráneo)
('2024-01-25', '22:00:00', 5, 4200.3, '0.89% Cu, 0.04% Mo, 0.14 g/ton Au', 22, 10, '22:00:00', '06:00:00', 'Extracción subterránea nocturna. Ventilación adecuada.', 50),
('2024-02-01', '22:00:00', 5, 4500.8, '0.91% Cu, 0.05% Mo, 0.15 g/ton Au', 23, 10, '22:00:00', '06:15:00', 'Incremento producción por mejor acceso a frentes.', 51),

-- Fresnillo - Lotes 56-60 (Plata)
('2024-02-14', '06:00:00', 29, 5800.4, '325 g/ton Ag, 0.9% Pb, 1.4% Zn', 4, 44, '06:00:00', '14:00:00', 'Extracción en veta Saucito. Alta ley de plata en vetas.', 56),
('2024-02-14', '14:00:00', 29, 5600.7, '320 g/ton Ag, 0.8% Pb, 1.3% Zn', 5, 35, '14:00:00', '22:00:00', 'Continuación operaciones. Estabilidad de labores verificada.', 56),

-- Pilbara - Lotes 61-65 (Hierro)
('2024-03-12', '06:00:00', 23, 15200.5, '62.5% Fe, 3.8% SiO2, 2.1% Al2O3', 6, 33, '06:00:00', '14:30:00', 'Extracción en formación Brockman. Alta producción por equipo.', 61),
('2024-03-19', '06:00:00', 23, 14800.8, '62.3% Fe, 3.9% SiO2, 2.2% Al2O3', 9, 7, '06:00:00', '14:45:00', 'Operación con vientos moderados. Control de polvo activo.', 62),

-- Goro - Lotes 66-69 (Níquel)
('2024-04-18', '06:00:00', 13, 6200.3, '1.58% Ni, 0.14% Co, 44% Fe', 13, 45, '06:00:00', '14:00:00', 'Extracción de lateritas niquelíferas. Material homogéneo.', 66),
('2024-04-25', '06:00:00', 13, 6500.6, '1.62% Ni, 0.15% Co, 43% Fe', 16, 38, '06:00:00', '14:15:00', 'Incremento en contenido de níquel. Zona de saprolito.', 67),

-- Mir - Lotes 70-73 (Diamantes)
('2024-05-15', '06:00:00', 15, 3800.7, '0.9 ct/ton, diamantes gem quality 28%', 17, 9, '06:00:00', '14:00:00', 'Extracción en chimenea kimberlítica. Material de alta calidad.', 70),
('2024-05-22', '06:00:00', 15, 4200.2, '1.1 ct/ton, diamantes gem quality 32%', 20, 36, '06:00:00', '14:30:00', 'Mejoría en ley de diamantes. Zona rica en macrocristales.', 71),

-- Greenbushes - Lotes 74-77 (Litio)
('2024-05-25', '06:00:00', 21, 5200.4, '2.89% Li2O, 125 ppm Ta2O5', 24, 45, '06:00:00', '14:00:00', 'Extracción en pegmatita principal. Alta ley de espodumeno.', 74),
('2024-06-01', '06:00:00', 21, 5400.8, '2.91% Li2O, 128 ppm Ta2O5', 17, 44, '06:00:00', '14:15:00', 'Incremento producción por mejor acceso a zona mineralizada.', 75),

-- Witwatersrand - Lotes 78-81 (Oro)
('2024-04-22', '22:00:00', 29, 3200.5, '8.5 g/ton Au, 35 g/ton Ag, 0.3% U3O8', 18, 20, '22:00:00', '06:00:00', 'Extracción subterránea profunda. Condiciones estables.', 78),
('2024-04-29', '22:00:00', 29, 3500.9, '8.8 g/ton Au, 36 g/ton Ag, 0.32% U3O8', 19, 30, '22:00:00', '06:15:00', 'Alta ley en conglomerados auríferos. Producción récord.', 79);

SELECT * FROM extraccion_diaria;

INSERT INTO Reactivos (Nombre_reactivo, Descripcion_reactivo, Unidad_medida) VALUES
-- Colectores para flotación de sulfuros
('Xantato Isopropílico', 'Colector fuerte para sulfuros de cobre y zinc', 'kg/ton'),
('Xantato Amílico', 'Colector selectivo para sulfuros de plomo y zinc', 'kg/ton'),
('Ditiofosfato', 'Colector para sulfuros de oro y plata', 'kg/ton'),

-- Espumantes para flotación
('MIBC', 'Espumante estándar para flotación de sulfuros', 'kg/ton'),
('Pine Oil', 'Espumante natural para flotación de óxidos', 'kg/ton'),
('Poliglicoles', 'Espumantes sintéticos de alta eficiencia', 'kg/ton'),

-- Modificadores de pH
('Cal Viva', 'Regulador de pH alcalino para flotación', 'kg/ton'),
('Cal Hidratada', 'Control de pH y depresor de pirita', 'kg/ton'),
('Ácido Sulfúrico', 'Ajuste de pH ácido para lixiviación', 'kg/ton'),
('Hidróxido de Sodio', 'Control de pH en circuitos alcalinos', 'kg/ton'),

-- Depresores
('Cianuro de Sodio', 'Depresor de pirita y sulfuros de zinc', 'kg/ton'),
('Sulfito de Sodio', 'Depresor de minerales oxidados', 'kg/ton'),
('Dextrina', 'Depresor de talco y minerales laminados', 'kg/ton'),
('Zinc Sulfato', 'Depresor de esfalerita en flotación Cu-Pb', 'kg/ton'),

-- Activadores
('Sulfato de Cobre', 'Activador de esfalerita y óxidos de cobre', 'kg/ton'),
('Carbonato de Sodio', 'Activador de minerales oxidados', 'kg/ton'),

-- Reactivos para lixiviación
('Cianuro de Sodio', 'Lixiviante para oro y plata', 'kg/ton'),
('Cianuro de Potasio', 'Lixiviante alternativo para oro', 'kg/ton'),
('Hipoclorito de Calcio', 'Oxidante en lixiviación de oro refractario', 'kg/ton'),

-- Aglomerantes y coagulantes
('Cal', 'Aglomerante para formación de pellets', 'kg/ton'),
('Bentonita', 'Ligante para peletización de mineral fino', 'kg/ton'),
('Policloruro de Aluminio', 'Coagulante para espesadores', 'kg/ton'),
('Polielectrolito Aniónico', 'Floculante para espesamiento', 'kg/ton'),
('Polielectrolito Catiónico', 'Floculante para relaves', 'kg/ton'),

-- Reactivos para tratamiento de aguas
('Hipoclorito de Sodio', 'Desinfección de aguas de proceso', 'L/m3'),
('Bisulfito de Sodio', 'Destrucción de cianuro residual', 'kg/m3'),
('Peróxido de Hidrógeno', 'Oxidante para tratamiento de efluentes', 'L/m3'),
('Cal Hidratada', 'Neutralización de drenaje ácido', 'kg/m3'),

-- Reactivos para hidrometalurgia
('Ácido Clorhídrico', 'Lixiviante para óxidos y carbonatos', 'L/ton'),
('Ácido Nítrico', 'Lixiviante para metales preciosos', 'L/ton'),
('Tiosulfato de Sodio', 'Lixiviante alternativo al cianuro', 'kg/ton'),
('Tiourea', 'Lixiviante para oro en medios ácidos', 'kg/ton'),

-- Reactivos para fundición
('Coque Metalúrgico', 'Combustible y reductor en hornos', 'kg/ton'),
('Fundente Silíceo', 'Formación de escoria en fundición', 'kg/ton'),
('Caliza', 'Fundente para formación de escoria básica', 'kg/ton'),
('Fluorita', 'Fluidificante de escorias', 'kg/ton'),

-- Reactivos para refinería
('Ácido Sulfúrico', 'Electrolito en refinación electrolítica', 'L/m3'),
('Resinas de Intercambio Iónico', 'Extracción por solventes', 'kg/m3'),
('Diluyentes Orgánicos', 'Fase orgánica en extracción por solventes', 'L/m3'),
('Extractantes LIX', 'Extracción selectiva de cobre', 'L/m3'),

-- Reactivos para control ambiental
('Carbón Activado', 'Adsorción de metales pesados', 'kg/m3'),
('Cal Viva', 'Estabilización de relaves', 'kg/ton'),
('Bentonita Sódica', 'Barreras hidráulicas', 'kg/m2'),
('Polímeros Superabsorbentes', 'Control de polvo en caminos', 'kg/m2'),

-- Específicos para litio
('Carbonato de Sodio', 'Precipitación de carbonato de litio', 'kg/m3'),
('Hidróxido de Calcio', 'Purificación de salmueras', 'kg/m3'),
('Cloruro de Calcio', 'Precipitación selectiva', 'kg/m3'),

-- Específicos para hierro
('Amoníaco', 'Reducción directa de mineral de hierro', 'kg/ton'),
('Gas Natural', 'Combustible para peletización', 'm3/ton'),
('Almidón', 'Ligante orgánico para pellets', 'kg/ton'),

-- Reactivos de laboratorio y control
('Agua Regia', 'Disolución de muestras para análisis', 'mL'),
('Ácido Nítrico Concentrado', 'Digestión de muestras geológicas', 'mL'),
('Agua Desionizada', 'Preparación de soluciones estándar', 'L'),
('Patrones de Calibración', 'Control analítico de procesos', 'unidades');

SELECT * FROM reactivos;

SELECT * FROM lote; -- 86
SELECT * FROM reactivos; -- 54
SELECT * FROM empleados; -- 46
SELECT * FROM tipo_mineral; -- 77

INSERT INTO Procesamiento_mineral (Codigo_lote, Fecha, Codigo_mineral, Cantidad_procesada, Metodo_procesamiento, Reactivo_usado, Cantidad_reactivo, Concentrado_obtenido, Masa_alimentacion, Ley_alimentacion, Masa_concentrado, Ley_concentrado, Ley_relaves, Calidad_producto, Codigo_empleado) VALUES
-- Escondida - Procesamiento de Cobre (Lotes 1-6)
(1, '2024-01-11', 3, 12500, 'Flotación', 1, '0.05 kg/ton', 'Concentrado de cobre 28% Cu, 0.8% Mo', 12500.00, 0.0068, 2850.00, 0.2800, 0.0012, 'Premium', 34),
(1, '2024-01-11', 3, 12500, 'Molienda', 7, '2.5 kg/ton', 'Mineral molido P80 150 micras', 12500.00, 0.0068, 12500.00, 0.0068, NULL, 'Estándar', 31),
(3, '2024-01-18', 3, 13200, 'Flotación', 2, '0.04 kg/ton', 'Concentrado de cobre 30% Cu, 1.2% Mo', 13200.00, 0.0075, 3100.00, 0.3000, 0.0015, 'Premium', 34),

-- Yanacocha - Procesamiento de Oro (Lotes 7-11)
(7, '2024-02-06', 9, 8500, 'Lixiviación', 16, '0.8 kg/ton', 'Oro precipitado 85% Au', 8500.00, 0.00095, 7.20, 0.8500, 0.00015, 'Estándar', 35),
(7, '2024-02-06', 9, 8500, 'Trituración', 7, '1.2 kg/ton', 'Mineral triturado P80 25 mm', 8500.00, 0.00095, 8500.00, 0.00095, NULL, 'Estándar', 30),
(9, '2024-02-13', 9, 7800, 'Lixiviación', 16, '0.75 kg/ton', 'Oro precipitado 88% Au', 7800.00, 0.00115, 8.50, 0.8800, 0.00018, 'Premium', 35),

-- Carajás - Procesamiento de Hierro (Lotes 12-17)
(12, '2024-03-16', 5, 18500, 'Separación magnética', 28, '0.8 kg/ton', 'Pellets de hierro 67% Fe', 18500.00, 0.6680, 15200.00, 0.6700, 0.1200, 'Premium', 36),
(12, '2024-03-16', 5, 18500, 'Molienda', 7, '1.5 kg/ton', 'Mineral molido para peletización', 18500.00, 0.6680, 18500.00, 0.6680, NULL, 'Estándar', 31),
(14, '2024-03-25', 5, 16200, 'Separación magnética', 28, '0.85 kg/ton', 'Pellets de hierro 66.5% Fe', 16200.00, 0.6350, 12500.00, 0.6650, 0.1500, 'Estándar', 36),

-- Cerrejón - Procesamiento de Carbón (Lotes 18-22)
(18, '2024-04-09', 23, 11200, 'Clasificación', 22, '0.02 kg/ton', 'Carbón lavado 6500 kcal/kg', 11200.00, 0.0000, 9800.00, 0.0000, 0.0000, 'Comercial', 37),
(18, '2024-04-09', 23, 11200, 'Separación magnética', 24, '0.01 kg/ton', 'Carbón desulfurado', 11200.00, 0.0000, 10500.00, 0.0000, 0.0000, 'Estándar', 37),
(20, '2024-04-16', 23, 9800, 'Clasificación', 22, '0.025 kg/ton', 'Carbón térmico 6400 kcal/kg', 9800.00, 0.0000, 8500.00, 0.0000, 0.0000, 'Comercial', 37),

-- Salar de Atacama - Procesamiento de Litio (Lotes 23-27)
(23, '2024-05-26', 35, 4500, 'Precipitación', 36, '12 kg/m3', 'Carbonato de litio 99.5% Li2CO3', 4500.00, 0.00175, 7.20, 0.9950, 0.00005, 'Premium', 38),
(23, '2024-05-26', 35, 4500, 'Evaporación solar', 7, '0.5 kg/m3', 'Salmueras concentradas 6% Li', 4500.00, 0.00175, 1800.00, 0.0600, NULL, 'Estándar', 38),
(25, '2024-06-02', 35, 4800, 'Precipitación', 36, '11.5 kg/m3', 'Carbonato de litio 99.3% Li2CO3', 4800.00, 0.00205, 9.20, 0.9930, 0.00006, 'Premium', 38),

-- Cobre Panama - Procesamiento de Cobre (Lotes 28-31)
(28, '2024-01-21', 3, 11500, 'Flotación', 1, '0.06 kg/ton', 'Concentrado de cobre 25% Cu', 11500.00, 0.0048, 2100.00, 0.2500, 0.0010, 'Estándar', 34),
(29, '2024-01-28', 3, 12200, 'Flotación', 2, '0.055 kg/ton', 'Concentrado de cobre 26% Cu', 12200.00, 0.0049, 2250.00, 0.2600, 0.0011, 'Estándar', 34),

-- San Cristóbal - Procesamiento Zinc-Plata (Lotes 32-35)
(32, '2024-03-06', 6, 9200, 'Flotación', 2, '0.07 kg/ton', 'Concentrado de zinc 52% Zn, 1200 g/ton Ag', 9200.00, 0.0435, 650.00, 0.5200, 0.0080, 'Premium', 39),
(32, '2024-03-06', 10, 9200, 'Flotación', 3, '0.03 kg/ton', 'Concentrado de plata 3800 g/ton Ag', 9200.00, 0.000088, 18.50, 0.0038, 0.000015, 'Premium', 39),

-- Pueblo Viejo - Procesamiento Oro (Lotes 36-39)
(36, '2024-02-19', 9, 7600, 'Lixiviación', 16, '0.9 kg/ton', 'Oro precipitado 86% Au', 7600.00, 0.00205, 15.80, 0.8600, 0.00035, 'Estándar', 35),
(37, '2024-02-26', 9, 7800, 'Lixiviación', 16, '0.85 kg/ton', 'Oro precipitado 89% Au', 7800.00, 0.00210, 17.20, 0.8900, 0.00028, 'Premium', 35),

-- Carlin Trend - Procesamiento Oro (Lotes 40-43)
(40, '2024-04-19', 9, 6800, 'Lixiviación', 16, '0.7 kg/ton', 'Oro precipitado 84% Au', 6800.00, 0.00175, 13.20, 0.8400, 0.00032, 'Estándar', 35),
(41, '2024-04-26', 9, 7200, 'Lixiviación', 16, '0.72 kg/ton', 'Oro precipitado 87% Au', 7200.00, 0.00180, 14.50, 0.8700, 0.00029, 'Premium', 35),

-- Collahuasi - Procesamiento Cobre (Lotes 44-49)
(44, '2024-01-09', 3, 13800, 'Flotación', 1, '0.045 kg/ton', 'Concentrado de cobre 29% Cu', 13800.00, 0.0078, 3450.00, 0.2900, 0.0014, 'Premium', 34),
(45, '2024-01-16', 3, 14200, 'Flotación', 2, '0.042 kg/ton', 'Concentrado de cobre 31% Cu', 14200.00, 0.0079, 3550.00, 0.3100, 0.0013, 'Premium', 34),

-- El Teniente - Procesamiento Cobre Subterráneo (Lotes 50-55)
(50, '2024-01-26', 3, 4200, 'Flotación', 1, '0.08 kg/ton', 'Concentrado de cobre 32% Cu', 4200.00, 0.0089, 1050.00, 0.3200, 0.0018, 'Premium', 34),
(51, '2024-02-02', 3, 4500, 'Flotación', 2, '0.075 kg/ton', 'Concentrado de cobre 33% Cu', 4500.00, 0.0091, 1150.00, 0.3300, 0.0016, 'Premium', 34),

-- Fresnillo - Procesamiento Plata (Lotes 56-60)
(56, '2024-02-15', 10, 5800, 'Flotación', 3, '0.035 kg/ton', 'Concentrado de plata 4200 g/ton Ag', 5800.00, 0.000325, 42.50, 0.0042, 0.000025, 'Premium', 39),
(56, '2024-02-15', 6, 5800, 'Flotación', 2, '0.065 kg/ton', 'Concentrado de plomo-zinc 45% Pb+Zn', 5800.00, 0.0230, 280.00, 0.4500, 0.0050, 'Estándar', 39),

-- Pilbara - Procesamiento Hierro (Lotes 61-65)
(61, '2024-03-13', 5, 15200, 'Separación magnética', 28, '0.75 kg/ton', 'Pellets de hierro 66.8% Fe', 15200.00, 0.6250, 11800.00, 0.6680, 0.1100, 'Premium', 36),
(62, '2024-03-20', 5, 14800, 'Separación magnética', 28, '0.78 kg/ton', 'Pellets de hierro 66.5% Fe', 14800.00, 0.6230, 11400.00, 0.6650, 0.1150, 'Estándar', 36),

-- Goro - Procesamiento Níquel (Lotes 66-69)
(66, '2024-04-19', 56, 6200, 'Hidrometalurgia', 25, '15 kg/ton', 'Níquel electrolítico 99.8% Ni', 6200.00, 0.0158, 92.50, 0.9980, 0.0008, 'Premium', 40),
(67, '2024-04-26', 56, 6500, 'Hidrometalurgia', 25, '14.5 kg/ton', 'Níquel electrolítico 99.7% Ni', 6500.00, 0.0162, 98.80, 0.9970, 0.0009, 'Premium', 40),

-- Mir - Procesamiento Diamantes (Lotes 70-73)
(70, '2024-05-16', 12, 3800, 'Concentrador espiral', 22, '0.005 kg/ton', 'Diamantes gem quality 85%', 3800.00, 0.0000009, 0.0032, 0.8500, 0.0000001, 'Premium', 41),
(71, '2024-05-23', 12, 4200, 'Concentrador espiral', 22, '0.0045 kg/ton', 'Diamantes gem quality 88%', 4200.00, 0.0000011, 0.0043, 0.8800, 0.00000012, 'Premium', 41),

-- Greenbushes - Procesamiento Litio (Lotes 74-77)
(74, '2024-05-26', 35, 5200, 'Flotación', 1, '0.12 kg/ton', 'Concentrado de espodumeno 6.5% Li2O', 5200.00, 0.0289, 220.00, 0.0650, 0.0050, 'Estándar', 38),
(75, '2024-06-02', 35, 5400, 'Flotación', 2, '0.115 kg/ton', 'Concentrado de espodumeno 6.8% Li2O', 5400.00, 0.0291, 225.00, 0.0680, 0.0048, 'Premium', 38),

-- Witwatersrand - Procesamiento Oro (Lotes 78-81)
(78, '2024-04-23', 9, 3200, 'Caja de pistón', 16, '1.2 kg/ton', 'Oro recuperado 82% Au', 3200.00, 0.0085, 25.80, 0.8200, 0.0018, 'Estándar', 35),
(79, '2024-04-30', 9, 3500, 'Caja de pistón', 16, '1.1 kg/ton', 'Oro recuperado 85% Au', 3500.00, 0.0088, 28.90, 0.8500, 0.0015, 'Premium', 35),

-- Procesos adicionales para completar
(5, '2024-02-03', 3, 12500, 'Molienda', 7, '2.3 kg/ton', 'Mineral molido para flotación', 12500.00, 0.0069, 12500.00, 0.0069, NULL, 'Estándar', 31),
(8, '2024-02-09', 9, 8200, 'Trituración', 7, '1.1 kg/ton', 'Mineral triturado para lixiviación', 8200.00, 0.00093, 8200.00, 0.00093, NULL, 'Estándar', 30),
(13, '2024-03-18', 5, 17600, 'Molienda', 7, '1.4 kg/ton', 'Mineral molido para separación magnética', 17600.00, 0.6650, 17600.00, 0.6650, NULL, 'Estándar', 31),
(19, '2024-04-23', 23, 10800, 'Clasificación', 22, '0.018 kg/ton', 'Carbón clasificado para lavado', 10800.00, 0.0000, 10800.00, 0.0000, NULL, 'Estándar', 37),
(26, '2024-06-11', 35, 4200, 'Evaporación solar', 7, '0.45 kg/m3', 'Salmueras preconcentradas', 4200.00, 0.00173, 1650.00, 0.0550, NULL, 'Estándar', 38);

SELECT * FROM procesamiento_mineral;

SELECT * FROM lote; -- 86
SELECT * FROM empleados; -- 46

INSERT INTO Analisis_de_laboratorio (Fecha, Hora, Codigo_lote, Tipo_analisis, Valor_obtenido_x_elemento, Codigo_empleado, Equipo_utilizado, Validacion_resultados) VALUES
-- Escondida - Análisis de Cobre (Lotes 1-6)
('2024-01-10', '08:30:00', 1, 'Químico', 'Cu: 0.68%, Mo: 0.06%, Au: 0.16 g/ton, Fe: 4.2%, S: 2.1%', 29, 'Espectrómetro de Emisión Óptica de Plasma', 'Resultados validados contra estándar certificado CRM-01. Precisión ±2% para Cu, ±5% para elementos traza. Control de calidad: OK'),
('2024-01-10', '14:15:00', 1, 'Mineralógico', 'Calcocita: 45%, Calcopirita: 35%, Bornita: 8%, Pirita: 7%, Gangas: 5%', 28, 'Microscopio Petrográfico', 'Análisis mineralógico confirma predominio de sulfuros de cobre. Asociación mineral consistente con pórfido cuprífero. Validación por XRD: OK'),
('2024-01-17', '09:00:00', 3, 'Químico', 'Cu: 0.75%, Mo: 0.07%, Au: 0.20 g/ton, Fe: 3.8%, S: 1.9%', 29, 'Espectrómetro de Masas de Plasma', 'Alta precisión para elementos traza. Validación con muestras duplicadas. RSD < 1.5% para elementos mayores'),

-- Yanacocha - Análisis de Oro (Lotes 7-11)
('2024-02-05', '10:30:00', 7, 'Químico', 'Au: 0.95 g/ton, Ag: 2.8 g/ton, As: 1200 ppm, Sb: 350 ppm', 29, 'Horno de Copelación', 'Análisis por fuego con colección de plata. Recuperación estándar: 99.2%. Validación con estándar interno OK'),
('2024-02-05', '15:45:00', 7, 'Mineralógico', 'Oro nativo: 65%, Electrum: 20%, Arsenopirita: 10%, Cuarzo: 5%', 28, 'Microscopio Electrónico de Barrido', 'Oro principalmente libre y en electrum. Asociación con arsenopirita confirmada. Análisis EDS: OK'),
('2024-02-12', '11:00:00', 9, 'Químico', 'Au: 1.15 g/ton, Ag: 3.5 g/ton, As: 1500 ppm, Sb: 420 ppm', 29, 'Espectrómetro de Masas de Plasma', 'Validación con método estándar EPA 6010. Límite de detección: 0.01 g/ton Au. Control de calidad: Aceptable'),

-- Carajás - Análisis de Hierro (Lotes 12-17)
('2024-03-15', '08:00:00', 12, 'Químico', 'Fe: 66.8%, SiO2: 1.1%, Al2O3: 0.8%, P: 0.04%, Mn: 0.12%', 29, 'Espectrómetro de Fluorescencia de Rayos X', 'Análisis rápido por FRX. Calibración con estándares de hematita. Precisión: ±0.5% para Fe'),
('2024-03-15', '13:20:00', 12, 'Físico y mecánico', 'Densidad: 4.8 g/cm3, Dureza: 6.5 Mohs, Work Index: 12.5 kWh/ton', 31, 'Molino de Bond', 'Índice de trabajo determinado según estándar ASTM. Validación con prueba repetitiva: ±3%'),
('2024-03-22', '09:30:00', 14, 'Químico', 'Fe: 63.5%, SiO2: 1.9%, Al2O3: 1.2%, P: 0.07%, Mn: 0.15%', 29, 'Espectrómetro de Fluorescencia de Rayos X', 'Análisis de itabiritos. Validación por método químico tradicional: OK'),

-- Cerrejón - Análisis de Carbón (Lotes 18-22)
('2024-04-08', '10:15:00', 18, 'Químico', 'Poder calorífico: 6400 kcal/kg, Cenizas: 9%, Humedad: 8%, Azufre: 0.6%', 29, 'Analizador de Carbón y Azufre', 'Análisis proximal completo. Validación con estándar NIST. Repetibilidad: ±50 kcal/kg'),
('2024-04-08', '16:00:00', 18, 'Físico y mecánico', 'Densidad aparente: 0.85 g/cm3, Tamaño: P80 45 mm, HGI: 55', 31, 'Tamizador o Ro-Tap', 'Análisis granulométrico estándar. Índice de molienda Hardgrove determinado. Validación: OK'),
('2024-04-15', '11:30:00', 20, 'Químico', 'Poder calorífico: 6150 kcal/kg, Cenizas: 11%, Humedad: 9%, Azufre: 0.7%', 29, 'Analizador de Carbón y Azufre', 'Control de calidad rutinario. Resultados dentro de especificaciones comerciales'),

-- Salar de Atacama - Análisis de Litio (Lotes 23-27)
('2024-05-25', '09:45:00', 23, 'Químico', 'Li: 1750 mg/L, K: 6.3%, Mg: 0.8%, B: 700 ppm, Ca: 0.2%', 29, 'Espectrómetro de Absorción Atómica', 'Análisis de salmueras por AAS. Validación con estándares acuosos. Límite detección Li: 0.1 mg/L'),
('2024-05-25', '14:30:00', 23, 'De superficie y química de procesos', 'pH: 7.2, Conductividad: 250 mS/cm, Densidad: 1.22 g/mL', 31, 'Horno de Secado y Estufa', 'Caracterización fisicoquímica de salmueras. Validación con métodos ASTM'),
('2024-06-01', '10:00:00', 25, 'Químico', 'Li: 2050 mg/L, K: 6.9%, Mg: 0.7%, B: 850 ppm, Ca: 0.18%', 29, 'Espectrómetro de Masas de Plasma', 'Alta sensibilidad para elementos traza. Validación cruzada AAS/ICP-MS: OK'),

-- Cobre Panama - Análisis de Cobre (Lotes 28-31)
('2024-01-20', '08:45:00', 28, 'Químico', 'Cu: 0.48%, Mo: 0.012%, Au: 0.08 g/ton, Fe: 3.5%, S: 1.8%', 29, 'Espectrómetro de Emisión Óptica de Plasma', 'Análisis rutinario control calidad. Validación con muestras de referencia. Precisión: ±3%'),
('2024-01-27', '13:15:00', 29, 'Mineralógico', 'Calcopirita: 40%, Bornita: 15%, Pirita: 25%, Gangas: 20%', 28, 'Difractómetro de Rayos X', 'Análisis por DRX confirma fases minerales. Cuantificación Rietveld: OK'),

-- San Cristóbal - Análisis Zinc-Plata (Lotes 32-35)
('2024-03-05', '09:30:00', 32, 'Químico', 'Zn: 4.35%, Pb: 0.85%, Ag: 88 g/ton, Fe: 12%, S: 15%', 29, 'Espectrómetro de Masas de Plasma', 'Análisis multi-elemental. Validación con estándares certificados. Control calidad: Aceptable'),
('2024-03-05', '15:00:00', 32, 'Metalúrgico', 'Recuperación Zn: 92%, Recuperación Ag: 85%, Concentrado Zn: 52%', 31, 'Celda de Flotación de Laboratorio', 'Pruebas de flotación batch. Optimización de reactivos. Validación con planta: OK'),

-- Pueblo Viejo - Análisis Oro (Lotes 36-39)
('2024-02-18', '10:45:00', 36, 'Químico', 'Au: 2.05 g/ton, Ag: 14 g/ton, As: 2.1%, Sb: 0.3%', 29, 'Horno de Copelación', 'Análisis por fuego con preconcentración. Validación con estándar interno PGM-1'),
('2024-02-25', '14:20:00', 37, 'Mineralógico', 'Oro: 70% libre, 25% en arsenopirita, 5% en cuarzo', 28, 'Microsonda Electrónica', 'Distribución de oro determinada. Asociación mineral confirmada. Análisis cuantitativo: OK'),

-- Carlin Trend - Análisis Oro (Lotes 40-43)
('2024-04-18', '11:15:00', 40, 'Químico', 'Au: 1.75 g/ton, As: 2.3%, Sb: 0.6%, Hg: 25 ppm', 29, 'Espectrómetro de Masas de Plasma', 'Análisis para oro refractario. Validación con digestión múltiple. Control calidad: OK'),
('2024-04-25', '16:30:00', 41, 'De superficie y química de procesos', 'Cianuro libre: 250 ppm, pH: 10.5, Oxígeno disuelto: 8.2 mg/L', 31, 'Horno de Secado y Estufa', 'Monitoreo proceso lixiviación. Parámetros dentro de especificaciones'),

-- Collahuasi - Análisis Cobre (Lotes 44-49)
('2024-01-08', '08:20:00', 44, 'Químico', 'Cu: 0.78%, Mo: 0.03%, Au: 0.08 g/ton, Re: 1.2 ppm', 29, 'Espectrómetro de Masas de Plasma', 'Análisis multi-elemental alta sensibilidad. Validación para renio: OK'),
('2024-01-15', '12:45:00', 45, 'Metalúrgico', 'Work Index: 14.2 kWh/ton, Abrasión: 0.32, Flotabilidad: Excelente', 31, 'Molino de Bond', 'Caracterización metalúrgica completa. Validación con pruebas piloto'),

-- El Teniente - Análisis Cobre Subterráneo (Lotes 50-55)
('2024-01-25', '23:30:00', 50, 'Químico', 'Cu: 0.89%, Mo: 0.04%, Au: 0.14 g/ton, Ag: 3.5 g/ton', 29, 'Espectrómetro de Emisión Óptica de Plasma', 'Análisis turno noche. Control calidad urgente para planificación mina'),
('2024-02-01', '22:45:00', 51, 'Mineralógico', 'Calcopirita: 55%, Bornita: 20%, Molibdenita: 2%, Pirita: 18%', 28, 'Microscopio Petrográfico', 'Análisis mineralógico nocturno. Validación con muestras diurnas: OK'),

-- Fresnillo - Análisis Plata (Lotes 56-60)
('2024-02-14', '09:15:00', 56, 'Químico', 'Ag: 325 g/ton, Pb: 0.9%, Zn: 1.4%, Au: 0.8 g/ton', 29, 'Espectrómetro de Masas de Plasma', 'Análisis plata por ICP-MS. Alta precisión para metales preciosos'),
('2024-02-14', '17:00:00', 56, 'Físico y mecánico', 'Dureza: 5.2 Mohs, Work Index: 11.8 kWh/ton, Densidad: 4.2 g/cm3', 31, 'Picnómetro', 'Caracterización física completa. Validación métodos estándar ASTM'),

-- Pilbara - Análisis Hierro (Lotes 61-65)
('2024-03-12', '08:30:00', 61, 'Químico', 'Fe: 62.5%, SiO2: 3.8%, Al2O3: 2.1%, P: 0.05%, LOI: 2.5%', 29, 'Espectrómetro de Fluorescencia de Rayos X', 'Análisis BIF. Validación con estándares de hierro. Precisión: ±0.3%'),
('2024-03-19', '13:10:00', 62, 'Mineralógico', 'Hematita: 70%, Goethita: 15%, Cuarzo: 10%, Otros: 5%', 28, 'Difractómetro de Rayos X', 'Análisis cuantitativo fases minerales. Validación Rietveld: OK'),

-- Goro - Análisis Níquel (Lotes 66-69)
('2024-04-18', '10:00:00', 66, 'Químico', 'Ni: 1.58%, Co: 0.14%, Fe: 44%, Mg: 12%, SiO2: 15%', 29, 'Espectrómetro de Absorción Atómica', 'Análisis lateritas niquelíferas. Validación con digestión ácida'),
('2024-04-25', '15:20:00', 67, 'De superficie y química de procesos', 'pH lixiviación: 1.8, Extracción Ni: 92%, Extracción Co: 85%', 31, 'Agitadores y Reactores de Lixiviación', 'Pruebas hidrometalúrgicas. Optimización parámetros proceso'),

-- Mir - Análisis Diamantes (Lotes 70-73)
('2024-05-15', '11:45:00', 70, 'Físico y mecánico', 'Diamantes: 0.9 ct/ton, Tamaño medio: 0.8 ct, Calidad: 85% gem', 31, 'Tamizador o Ro-Tap', 'Análisis granulométrico y calidad diamantes. Validación visual: OK'),
('2024-05-22', '16:15:00', 71, 'Mineralógico', 'Diamante: 95% octaédrico, 5% maclas, Inclusiones: olivino, piropo', 28, 'Microscopio Electrónico de Barrido', 'Caracterización calidad diamantes. Análisis inclusiones: OK'),

-- Greenbushes - Análisis Litio (Lotes 74-77)
('2024-05-25', '09:00:00', 74, 'Químico', 'Li2O: 2.89%, Ta2O5: 125 ppm, Fe2O3: 0.8%, SiO2: 65%', 29, 'Espectrómetro de Fluorescencia de Rayos X', 'Análisis pegmatitas. Validación con estándares litio'),
('2024-06-01', '14:40:00', 75, 'Metalúrgico', 'Recuperación Li: 78%, Concentrado: 6.8% Li2O, Work Index: 13.5', 31, 'Celda de Flotación de Laboratorio', 'Pruebas flotación espodumeno. Optimización proceso'),

-- Witwatersrand - Análisis Oro (Lotes 78-81)
('2024-04-22', '23:15:00', 78, 'Químico', 'Au: 8.5 g/ton, U3O8: 0.3%, Ag: 35 g/ton, S: 3.2%', 29, 'Horno de Copelación', 'Análisis conglomerados auríferos. Validación método fuego'),
('2024-04-29', '22:30:00', 79, 'Ambiental', 'Radón: 120 Bq/m3, Polvo respirable: 1.8 mg/m3, Ruido: 85 dB', 31, 'Analizador de Carbón y Azufre', 'Monitoreo ambiental subterráneo. Cumplimiento normativa'),

-- Análisis adicionales para completar
('2024-01-11', '16:00:00', 2, 'Químico', 'Cu: 0.67%, Mo: 0.05%, Au: 0.15 g/ton, Fe: 4.0%, S: 2.0%', 29, 'Espectrómetro de Emisión Óptica de Plasma', 'Control calidad rutinario. Validación cruzada: OK'),
('2024-02-06', '12:30:00', 8, 'Físico y mecánico', 'Permeabilidad: 850 mD, Porosidad: 12%, Densidad: 2.4 g/cm3', 31, 'Picnómetro', 'Caracterización para lixiviación. Validación: Aceptable'),
('2024-03-16', '17:15:00', 13, 'Metalúrgico', 'Separación magnética: Recuperación Fe 95%, Ley concentrado 67%', 31, 'Celda de Flotación de Laboratorio', 'Pruebas concentración. Validación con planta industrial'),
('2024-04-09', '14:00:00', 19, 'Ambiental', 'Emisiones partículas: 45 μg/m3, SO2: 80 μg/m3, NOx: 120 μg/m3', 31, 'Horno de Secado y Estufa', 'Monitoreo calidad aire. Cumplimiento estándares ambientales'),
('2024-05-26', '11:20:00', 24, 'De superficie y química de procesos', 'EvaporaciÓn: 8 mm/día, Precipitación: 0 mm, Humedad: 25%', 31, 'Analizador de Tamaño de Partícula por Láser', 'Monitoreo condiciones evaporación. Validación datos meteorológicos');

SELECT * FROM analisis_de_laboratorio;

INSERT INTO Seguridad_minera (Fecha, Zona_inspeccion, Tipo_inspeccion, Inspector, Hallazgos, Tipo_riesgo, Nivel_riesgo, Accion_correctiva, Responsable_implementacion, Fecha_limite_implementar) VALUES
-- Inspecciones en Escondida (Operaciones Cobre)
('2024-01-08', 'Maquinaria y equipos', 'Rutinaria', 'Diego Castillo', 'Falta de guarda de protección en polea de excavadora CAT EX3600. Cable de tierra desgastado en equipo eléctrico', 'Mecánico', 'Alto', 'Instalar guarda de protección inmediatamente. Reemplazar cable de tierra. Verificar todos los equipos similares', 33, '2024-01-10'),
('2024-01-15', 'Puesto de trabajo', 'Específica', 'Alejandro Navarro', 'Operador sin EPP completo: falta protección auditiva en área de perforación. Iluminación insuficiente en turno noche', 'Físico', 'Moderado', 'Proveer protección auditiva adecuada. Instalar reflectores adicionales. Capacitar en uso correcto de EPP', 45, '2024-01-18'),
('2024-01-22', 'Instalaciones', 'Rutinaria', 'Patricia Rojas', 'Fuga menor en línea de combustible de taller. Área de almacenamiento de lubricantes sin contención secundaria', 'Químico', 'Importante', 'Reparar fuga inmediatamente. Instalar berma de contención. Revisar todas las líneas de combustible', 30, '2024-01-25'),

-- Inspecciones en Yanacocha (Operaciones Oro)
('2024-02-05', 'Seguridad y salud', 'Específica', 'Valentina Castro', 'Niveles de cianuro en aire cercanos a límite permisible en planta de lixiviación. Monitoreo insuficiente', 'Químico', 'Alto', 'Reforzar sistema de ventilación. Incrementar frecuencia de monitoreo. Implementar protocolo de emergencia', 35, '2024-02-08'),
('2024-02-12', 'Áreas comunes', 'Rutinaria', 'Diego Castillo', 'Orden y limpieza deficiente en comedor de personal. Acumulación de residuos orgánicos', 'Biológico', 'Menor', 'Implementar programa de limpieza diaria. Colocar contenedores adicionales. Capacitar al personal', 37, '2024-02-15'),
('2024-02-19', 'Maquinaria y equipos', 'Rutinaria', 'Alejandro Navarro', 'Sistema de frenos de camión CAT 793F con desgaste irregular. Presión de neumáticos incorrecta', 'Mecánico', 'Importante', 'Realizar mantenimiento correctivo de frenos. Verificar presión en toda la flota. Capacitar en inspección preoperacional', 37, '2024-02-22'),

-- Inspecciones en Carajás (Operaciones Hierro)
('2024-03-10', 'Puesto de trabajo', 'Específica', 'Patricia Rojas', 'Exposición a polvo de sílice en área de chancado. Sistema de supresión de polvo inoperativo', 'Ambiental', 'Alto', 'Reparar sistema de supresión inmediatamente. Proveer respiradores N95. Implementar monitoreo continuo', 31, '2024-03-13'),
('2024-03-17', 'Instalaciones', 'Rutinaria', 'Valentina Castro', 'Estructura de pasarela con corrosión avanzada. Barandillas flojas en acceso a planta', 'Mecánico', 'Importante', 'Reemplazar estructura corroída. Apretar y soldar barandillas. Inspeccionar todas las pasarelas', 36, '2024-03-20'),
('2024-03-24', 'Documentación', 'Específica', 'Diego Castillo', 'Permisos de trabajo de alto riesgo vencidos. Procedimientos no actualizados según nueva normativa', 'Psicosocial', 'Moderado', 'Renovar todos los permisos vencidos. Actualizar procedimientos. Capacitar al personal en cambios', 34, '2024-03-27'),

-- Inspecciones en Cerrejón (Operaciones Carbón)
('2024-04-05', 'Seguridad y salud', 'Rutinaria', 'Alejandro Navarro', 'Niveles de metano en galería subterránea cercanos a LEL. Ventilación insuficiente', 'Químico', 'Muy alto', 'Evacuar área inmediatamente. Reforzar ventilación. Implementar monitoreo continuo de gases', 20, '2024-04-08'),
('2024-04-12', 'Maquinaria y equipos', 'Específica', 'Patricia Rojas', 'Sistema de detección de fuego en taller con falsas alarmas. Extintores con mantenimiento vencido', 'Mecánico', 'Importante', 'Calibrar sistema de detección. Reemplazar extintores vencidos. Capacitar en uso de extintores', 30, '2024-04-15'),
('2024-04-19', 'Áreas comunes', 'Rutinaria', 'Valentina Castro', 'Condiciones ergonómicas deficientes en sala de control. Sillas sin ajuste lumbar adecuado', 'Ergonómico', 'Moderado', 'Reemplazar mobiliario ergonómico. Implementar pausas activas. Capacitar en ergonomía', 38, '2024-04-22'),

-- Inspecciones en Salar de Atacama (Operaciones Litio)
('2024-05-20', 'Calidad', 'Específica', 'Diego Castillo', 'Contaminación cruzada en muestras de salmuera. Protocolos de limpieza no seguidos', 'Químico', 'Menor', 'Reforzar capacitación en protocolos. Implementar controles de calidad. Auditoría de procesos', 29, '2024-05-23'),
('2024-05-27', 'Instalaciones', 'Rutinaria', 'Alejandro Navarro', 'Corrosión en estructuras metálicas por ambiente salino. Pintura de protección desgastada', 'Ambiental', 'Moderado', 'Aplicar pintura epóxica anticorrosiva. Implementar programa de mantenimiento preventivo', 39, '2024-05-30'),
('2024-06-03', 'Puesto de trabajo', 'Específica', 'Patricia Rojas', 'Exposición a radiación UV en trabajadores de pozas de evaporación. Protectores solares no disponibles', 'Físico', 'Importante', 'Proveer protectores solares FPS 50+. Instalar toldos de sombra. Rotar personal en áreas expuestas', 36, '2024-06-06'),

-- Inspecciones en Cobre Panama
('2024-01-18', 'Maquinaria y equipos', 'Rutinaria', 'Valentina Castro', 'Fugas hidráulicas en cargador frontal. Piso resbaladizo por aceite derramado', 'Mecánico', 'Alto', 'Reparar fugas inmediatamente. Limpiar y aplicar absorbente. Implementar inspecciones diarias', 45, '2024-01-21'),
('2024-01-25', 'Seguridad y salud', 'Específica', 'Diego Castillo', 'Estrés térmico en trabajadores por alta humedad y temperatura. Protocolo de hidratación no seguido', 'Psicosocial', 'Importante', 'Implementar estaciones de hidratación. Rotar personal. Monitorear índices de estrés térmico', 33, '2024-01-28'),

-- Inspecciones en San Cristóbal (Zinc-Plata)
('2024-03-03', 'Documentación', 'Rutinaria', 'Alejandro Navarro', 'MSDS de reactivos químicos no actualizados. Hojas de seguridad en idioma no comprensible', 'Químico', 'Moderado', 'Actualizar todas las MSDS. Traducir a idioma local. Capacitar en manejo seguro', 39, '2024-03-06'),
('2024-03-10', 'Instalaciones', 'Específica', 'Patricia Rojas', 'Ventilación insuficiente en laboratorio químico. Extracción localizada inoperativa', 'Químico', 'Importante', 'Reparar sistema de extracción. Implementar ventilación forzada. Monitorear calidad de aire', 29, '2024-03-13'),

-- Inspecciones en Pueblo Viejo (Oro)
('2024-02-16', 'Áreas comunes', 'Rutinaria', 'Valentina Castro', 'Condiciones sanitarias deficientes en campamento. Limpieza de baños insuficiente', 'Biológico', 'Menor', 'Reforzar servicio de limpieza. Proveer insumos de higiene. Capacitar al personal', 37, '2024-02-19'),
('2024-02-23', 'Maquinaria y equipos', 'Específica', 'Diego Castillo', 'Protecciones removidas en transportador de faja. Sistema de parada de emergencia obstruido', 'Mecánico', 'Alto', 'Reinstalar protecciones inmediatamente. Despejar acceso a paradas de emergencia. Capacitar operadores', 44, '2024-02-26'),

-- Inspecciones en Carlin Trend (Oro)
('2024-04-15', 'Puesto de trabajo', 'Rutinaria', 'Alejandro Navarro', 'Iluminación de emergencia inoperativa en áreas subterráneas. Señalización deficiente', 'Físico', 'Importante', 'Reparar sistema de iluminación. Instalar señalización fotoluminiscente. Realizar simulacro de evacuación', 10, '2024-04-18'),
('2024-04-22', 'Seguridad y salud', 'Específica', 'Patricia Rojas', 'Exposición a mercurio en laboratorio. Campana de extracción con flujo insuficiente', 'Químico', 'Alto', 'Reemplazar campana de extracción. Implementar monitoreo biológico. Proveer EPP específico', 35, '2024-04-25'),

-- Inspecciones en Collahuasi (Cobre)
('2024-01-12', 'Calidad', 'Rutinaria', 'Valentina Castro', 'Equipos de medición ambiental sin calibración. Datos de monitoreo no confiables', 'Ambiental', 'Moderado', 'Calibrar todos los equipos. Implementar programa de calibración. Validar datos históricos', 31, '2024-01-15'),
('2024-01-19', 'Instalaciones', 'Específica', 'Diego Castillo', 'Estructura de soporte de tuberías con fatiga metálica. Vibraciones excesivas', 'Mecánico', 'Alto', 'Reforzar estructura. Instalar amortiguadores. Realizar análisis de vibraciones', 36, '2024-01-22'),

-- Inspecciones en El Teniente (Cobre Subterráneo)
('2024-01-28', 'Seguridad y salud', 'Rutinaria', 'Alejandro Navarro', 'Niveles de ruido en frente de trabajo superan 85 dBA. Protección auditiva inadecuada', 'Físico', 'Importante', 'Proveer protección auditiva con mayor atenuación. Rotar personal. Implementar controles de ingeniería', 10, '2024-01-31'),
('2024-02-04', 'Puesto de trabajo', 'Específica', 'Patricia Rojas', 'Posturas forzadas en operadores de LHD. Asientos sin ajuste ergonómico', 'Ergonómico', 'Moderado', 'Reemplazar asientos por modelos ergonómicos. Implementar pausas activas. Capacitar en posturas correctas', 40, '2024-02-07'),

-- Inspecciones en Fresnillo (Plata)
('2024-02-13', 'Documentación', 'Rutinaria', 'Valentina Castro', 'Registros de capacitación incompletos. Certificaciones vencidas en trabajadores', 'Psicosocial', 'Menor', 'Completar registros de capacitación. Renovar certificaciones. Implementar sistema de recordatorios', 39, '2024-02-16'),
('2024-02-20', 'Maquinaria y equipos', 'Específica', 'Diego Castillo', 'Frenos de emergencia en molinos con tiempo de respuesta lento. Sistema hidráulico con contaminación', 'Mecánico', 'Alto', 'Revisar y ajustar frenos de emergencia. Cambiar fluido hidráulico. Implementar monitoreo continuo', 31, '2024-02-23'),

-- Inspecciones en Pilbara (Hierro)
('2024-03-11', 'Áreas comunes', 'Rutinaria', 'Alejandro Navarro', 'Orden y limpieza deficiente en comedor. Acumulación de residuos', 'Biológico', 'Insignificante', 'Reforzar servicio de limpieza. Colocar contenedores adicionales. Capacitar al personal', 37, '2024-03-14'),
('2024-03-18', 'Calidad', 'Específica', 'Patricia Rojas', 'Controles de calidad en proceso de peletización no estandarizados. Variabilidad en producto final', 'Ambiental', 'Moderado', 'Estandarizar procedimientos de control. Capacitar operadores. Implementar SPC', 36, '2024-03-21'),

-- Inspecciones en Goro (Níquel)
('2024-04-16', 'Instalaciones', 'Rutinaria', 'Valentina Castro', 'Corrosión en tuberías de proceso por medio ácido. Aislamiento térmico deteriorado', 'Químico', 'Importante', 'Reemplazar tuberías corroídas. Instalar aislamiento resistente a ácidos. Implementar programa de inspección', 40, '2024-04-19'),
('2024-04-23', 'Seguridad y salud', 'Específica', 'Diego Castillo', 'Exposición a niebla ácida en área de lixiviación. EPP inadecuado para protección respiratoria', 'Químico', 'Alto', 'Proveer respiradores de presión positiva. Instalar cortinas de aire. Implementar monitoreo ambiental', 40, '2024-04-26'),

-- Inspecciones en Mir (Diamantes)
('2024-05-14', 'Puesto de trabajo', 'Rutinaria', 'Alejandro Navarro', 'Iluminación insuficiente en área de clasificación de diamantes. Fatiga visual en operadores', 'Ergonómico', 'Moderado', 'Mejorar iluminación a 1000 lux. Implementar pausas visuales. Rotar personal periódicamente', 41, '2024-05-17'),
('2024-05-21', 'Maquinaria y equipos', 'Específica', 'Patricia Rojas', 'Protecciones removidas en equipos de concentración. Acceso a partes móviles sin barreras', 'Mecánico', 'Alto', 'Reinstalar todas las protecciones. Bloquear equipos hasta corrección. Capacitar en peligros mecánicos', 41, '2024-05-24'),

-- Inspecciones en Greenbushes (Litio)
('2024-05-24', 'Documentación', 'Rutinaria', 'Valentina Castro', 'Procedimientos de emergencia por incendio de litio no actualizados. Simulacros no realizados', 'Químico', 'Importante', 'Actualizar procedimientos de emergencia. Realizar simulacro mensual. Capacitar en extinción de litio', 38, '2024-05-27'),
('2024-05-31', 'Áreas comunes', 'Específica', 'Diego Castillo', 'Almacenamiento inadecuado de reactivos de flotación. Incompatibilidad química en bodega', 'Químico', 'Alto', 'Reorganizar almacenamiento por compatibilidad. Instalar contención secundaria. Capacitar en manejo seguro', 38, '2024-06-03'),

-- Inspecciones en Witwatersrand (Oro Subterráneo)
('2024-04-21', 'Seguridad y salud', 'Rutinaria', 'Alejandro Navarro', 'Niveles de radón en galerías profundas superan límites. Ventilación insuficiente', 'Físico', 'Muy alto', 'Reforzar sistema de ventilación. Implementar monitoreo continuo. Rotar personal de áreas críticas', 40, '2024-04-24'),
('2024-04-28', 'Puesto de trabajo', 'Específica', 'Patricia Rojas', 'Estrés por calor en niveles profundos. Temperatura superior a 35°C con alta humedad', 'Psicosocial', 'Importante', 'Instalar sistemas de refrigeración. Implementar protocolo de hidratación. Rotar personal frecuentemente', 40, '2024-05-01'),

-- Inspecciones adicionales para completar
('2024-01-29', 'Calidad', 'Rutinaria', 'Valentina Castro', 'Controles de calidad en análisis de laboratorio no estandarizados. Variabilidad en resultados', 'Ambiental', 'Moderado', 'Estandarizar métodos analíticos. Implementar controles estadísticos. Capacitar técnicos', 29, '2024-02-01'),
('2024-02-26', 'Instalaciones', 'Específica', 'Diego Castillo', 'Estructuras de soporte en tajo con signos de inestabilidad. Monitoreo geotécnico insuficiente', 'Mecánico', 'Muy alto', 'Implementar monitoreo geotécnico continuo. Reforzar estructuras. Evacuar áreas críticas', 33, '2024-02-29'),
('2024-03-25', 'Documentación', 'Rutinaria', 'Alejandro Navarro', 'Permisos de trabajo de alto riesgo no disponibles en sitio. Procedimientos no seguidos', 'Psicosocial', 'Importante', 'Implementar sistema de permisos en línea. Capacitar en procedimientos. Realizar auditorías sorpresa', 34, '2024-03-28'),
('2024-04-30', 'Áreas comunes', 'Específica', 'Patricia Rojas', 'Condiciones de higiene en campamento deficientes. Control de plagas insuficiente', 'Biológico', 'Menor', 'Contratar servicio profesional de control de plagas. Mejorar limpieza. Capacitar al personal', 37, '2024-05-03'),
('2024-05-28', 'Maquinaria y equipos', 'Rutinaria', 'Valentina Castro', 'Sistemas de alarma en equipos críticos con fallas intermitentes. Mantenimiento preventivo atrasado', 'Mecánico', 'Alto', 'Reparar sistemas de alarma. Ejecutar mantenimiento pendiente. Implementar programa preventivo', 30, '2024-05-31');

SELECT * FROM seguridad_minera;
ALTER TABLE Seguridad_minera AUTO_INCREMENT = 1;

TRUNCATE TABLE Seguridad_minera;

INSERT INTO Visitantes (Id_visitante, Nombre_visitante, Apellido_visitante, Motivo_visita, Fecha_visita, Hora_llegada, Hora_salida) VALUES
-- Visitas técnicas y de auditoría
(1001, 'María', 'González', 'Auditoría de sistema de gestión ambiental ISO 14001', '2024-01-15', '08:30:00', '16:45:00'),
(1002, 'Roberto', 'Silva', 'Inspección de seguridad minera - SERNAGEOMIN', '2024-01-22', '09:00:00', '17:30:00'),
(1003, 'Ana', 'Martínez', 'Evaluación de cumplimiento normativo ambiental', '2024-02-05', '08:15:00', '15:20:00'),
(1004, 'Carlos', 'López', 'Auditoría de sistema de calidad ISO 9001', '2024-02-12', '10:00:00', '18:00:00'),
(1005, 'Elena', 'Ramírez', 'Verificación de procedimientos de seguridad', '2024-03-08', '08:45:00', '16:15:00'),

-- Visitas de proveedores y contratistas
(2001, 'Fernando', 'Castro', 'Mantenimiento especializado de equipos CAT', '2024-01-18', '07:30:00', '14:20:00'),
(2002, 'Gabriela', 'Rojas', 'Instalación de sistema de monitoreo ambiental', '2024-01-25', '09:15:00', '17:45:00'),
(2003, 'Javier', 'Mendoza', 'Servicio técnico espectrómetros de laboratorio', '2024-02-08', '08:00:00', '12:30:00'),
(2004, 'Lucía', 'Torres', 'Capacitación en nuevos reactivos de flotación', '2024-02-19', '10:30:00', '16:00:00'),
(2005, 'Miguel', 'Santos', 'Mantenimiento predictivo de equipos críticos', '2024-03-12', '07:00:00', '15:45:00'),

-- Visitas académicas y de investigación
(3001, 'Dr. Alejandro', 'Herrera', 'Investigación geológica - Universidad de Chile', '2024-01-30', '09:30:00', '17:00:00'),
(3002, 'Dra. Carolina', 'Vargas', 'Estudio de impacto ambiental - Universidad Católica', '2024-02-14', '08:45:00', '16:30:00'),
(3003, 'Ing. Patricia', 'Navarro', 'Práctica profesional estudiantes de minería', '2024-02-28', '08:00:00', '18:00:00'),
(3004, 'Dr. Ricardo', 'Peña', 'Proyecto investigación hidrogeología minera', '2024-03-15', '10:00:00', '16:45:00'),
(3005, 'MSc. Daniela', 'Ortega', 'Tesis posgrado en metalurgia extractiva', '2024-03-22', '09:15:00', '15:30:00'),

-- Visitas gubernamentales y autoridades
(4001, 'Juan', 'Morales', 'Inspección Ministerio de Minería', '2024-02-01', '10:00:00', '14:30:00'),
(4002, 'Marcela', 'Fuentes', 'Supervisión Dirección del Trabajo', '2024-02-16', '11:00:00', '16:00:00'),
(4003, 'Sergio', 'Delgado', 'Visita Seremi de Salud - Control sanitario', '2024-03-05', '09:30:00', '13:45:00'),
(4004, 'Verónica', 'Cortés', 'Coordinación Municipalidad de Calama', '2024-03-18', '08:45:00', '12:15:00'),
(4005, 'Andrés', 'Pizarro', 'Inspección Servicio Nacional de Geología', '2024-04-02', '10:15:00', '17:00:00'),

-- Visitas de inversionistas y accionistas
(5001, 'Robert', 'Johnson', 'Due diligence financiero - Fondo de Inversión', '2024-01-20', '11:00:00', '15:30:00'),
(5002, 'Sarah', 'Miller', 'Evaluación desempeño operacional - Accionista', '2024-02-09', '09:45:00', '16:15:00'),
(5003, 'Michael', 'Chen', 'Análisis expansión proyectos - Directorio', '2024-02-23', '10:30:00', '17:45:00'),
(5004, 'Jennifer', 'Wilson', 'Revisión estrategia sustentabilidad - Inversor', '2024-03-14', '08:30:00', '14:00:00'),
(5005, 'David', 'Brown', 'Evaluación gestión de riesgos - Auditor interno', '2024-03-28', '09:00:00', '16:30:00'),

-- Visitas de comunidades y relaciones comunitarias
(6001, 'Pedro', 'Araya', 'Representante comunidad local - Diálogo social', '2024-02-07', '14:00:00', '17:30:00'),
(6002, 'Rosa', 'Quispe', 'Líder comunidad indígena - Consulta previa', '2024-02-21', '10:00:00', '15:45:00'),
(6003, 'Mario', 'Yañez', 'Asociación de pequeños mineros - Capacitación', '2024-03-07', '08:30:00', '13:00:00'),
(6004, 'Isabel', 'Mamani', 'Organización social - Programa de desarrollo local', '2024-03-21', '11:15:00', '16:30:00'),
(6005, 'Héctor', 'Cáceres', 'Comité ambiental comunitario - Monitoreo participativo', '2024-04-04', '09:45:00', '14:15:00'),

-- Visitas técnicas internacionales
(7001, 'Prof. Kenji', 'Tanaka', 'Delegación técnica japonesa - Tecnología minera', '2024-01-24', '08:00:00', '17:00:00'),
(7002, 'Dr. Hans', 'Müller', 'Especialista alemán - Procesos hidrometalúrgicos', '2024-02-13', '09:30:00', '16:45:00'),
(7003, 'Ing. Pierre', 'Dubois', 'Consultor francés - Gestión de relaves', '2024-02-27', '10:15:00', '15:30:00'),
(7004, 'Dra. Emma', 'Zhang', 'Delegación china - Transferencia tecnológica', '2024-03-19', '08:45:00', '17:15:00'),
(7005, 'Mr. James', 'O Connor', 'Especialista australiano - Minería subterránea', '2024-04-01', '07:30:00', '16:00:00'),

-- Visitas de medios de comunicación
(8001, 'Andrea', 'Bustos', 'Periodista Revista Minería Chilena', '2024-02-02', '10:00:00', '14:30:00'),
(8002, 'Pablo', 'Salazar', 'Reportero Diario Financiero', '2024-02-17', '11:30:00', '16:00:00'),
(8003, 'Camila', 'Reyes', 'Productora Canal 24 Horas', '2024-03-06', '09:00:00', '15:45:00'),
(8004, 'Rodrigo', 'Vega', 'Fotógrafo National Geographic', '2024-03-20', '08:15:00', '17:30:00'),
(8005, 'Natalia', 'Cruz', 'Periodista especializada en sustentabilidad', '2024-04-05', '10:45:00', '16:15:00'),

-- Visitas de competencia y benchmarking
(9001, 'Luis', 'Fernández', 'Gerente operaciones minera competidora - Benchmarking', '2024-01-26', '09:00:00', '13:30:00'),
(9002, 'Carmen', 'Díaz', 'Especialista procesos - Intercambio tecnológico', '2024-02-15', '10:30:00', '15:00:00'),
(9003, 'Alberto', 'Ruiz', 'Jefe mantenimiento - Mejores prácticas', '2024-03-01', '08:45:00', '14:15:00'),
(9004, 'Sandra', 'Moreno', 'Superintendente seguridad - Benchmarking', '2024-03-16', '11:00:00', '16:30:00'),
(9005, 'Francisco', 'Gutiérrez', 'Director sustentabilidad - Intercambio experiencias', '2024-03-30', '09:30:00', '15:45:00'),

-- Visitas especiales y VIP
(10001, 'Ministro', 'Vergara', 'Visita oficial Ministerio de Minería', '2024-02-28', '11:00:00', '16:00:00'),
(10002, 'Embajador', 'Williams', 'Delegación diplomática australiana', '2024-03-13', '10:15:00', '15:30:00'),
(10003, 'Director', 'Regional', 'Autoridad regional - Coordinación territorial', '2024-03-27', '09:00:00', '13:45:00'),
(10004, 'Presidente', 'Ejecutivo', 'Visita corporativa - Revisión estratégica', '2024-04-08', '08:30:00', '17:00:00'),
(10005, 'Delegación', 'Internacional', 'Misión comercial países nórdicos', '2024-04-12', '10:00:00', '16:45:00');

SELECT * FROM visitantes;

INSERT INTO Incidentes_accidentes (Fecha, Hora, Ubicacion, Tipo, Descripcion, Persona_involucrada, Gravedad, Causa_identificada, Consecuencias, Atencion_medica_req, Tiempo_inoperatividad, Medidas_preventivas) VALUES
-- Escondida - Incidentes Operacionales
('2024-01-12', '14:30:00', 'Tajo abierto Escondida - Zona Norte', 'Incidente', 'Caída de roca de 2 toneladas a 50 metros de equipo operativo. Material desprendido de talud superior sin impacto a personas o equipos', 'Empleado', 'Leve', 'Falta de control de taludes post-voladura. Monitoreo geotécnico insuficiente', 'Daño psicológico al operador. Parada preventiva de operaciones por 4 horas', 'Primeros auxilios psicológicos', '4 horas en área afectada', 'Reforzar control de taludes. Implementar radar de monitoreo continuo'),
('2024-01-25', '08:15:00', 'Planta concentradora Escondida - Molino SAG', 'Accidente', 'Operador resbaló en piso mojado por fuga de agua de proceso. Golpe en cabeza contra estructura metálica', 'Empleado', 'Moderada', 'Falta de señalización de piso mojado. EPP inadecuado (casco no ajustado)', 'Conmoción cerebral leve. Cortes superficiales. Incapacidad médica 3 días', 'Urgencia hospitalaria', '2 horas en área de molienda', 'Implementar protocolo de limpieza inmediata. Mejorar drenajes. Capacitar en uso EPP'),

-- Yanacocha - Incidentes Químicos
('2024-02-08', '11:20:00', 'Planta de lixiviación Yanacocha - Área de cianuro', 'Incidente', 'Fuga menor en válvula de línea de cianuro. Derrame contenido en área de contención', 'Empleado', 'Leve', 'Válvula con desgaste por corrosión. Mantenimiento preventivo atrasado', 'Exposición mínima a vapores. Nerviosismo en operadores. Parada preventiva', 'Primeros auxilios', '6 horas en planta lixiviación', 'Reemplazar válvulas críticas. Implementar inspección semanal. Capacitar en respuesta derrames'),
('2024-02-20', '16:45:00', 'Laboratorio químico Yanacocha', 'Accidente', 'Quemadura química grado 1 en mano de técnico por manipulación de ácido sin guantes adecuados', 'Empleado', 'Moderada', 'Falta de EPP específico. Procedimiento no seguido. Presión por resultados', 'Quemaduras en mano derecha. Incapacidad 5 días. Trauma psicológico', 'Se remite a ARL', '3 horas en laboratorio', 'Proveer guantes resistentes a ácidos. Implementar doble verificación. Reforzar capacitación'),

-- Carajás - Incidentes Equipos Pesados
('2024-03-18', '07:30:00', 'Tajo Carajás - Línea de camiones 400 ton', 'Incidente', 'Colisión menor entre camión 797F y bulldozer D11T a baja velocidad. Daños materiales menores', 'Empleado', 'Leve', 'Falta de comunicación por radio. Visibilidad reducida por polvo. Fatiga operador', 'Daños en defensa camión y hoja bulldozer. Estrés en operadores', 'Primeros auxilios psicológicos', '8 horas para reparaciones', 'Implementar sistema de comunicación redundante. Mejorar supresión de polvo. Rotar operadores'),
('2024-03-28', '22:15:00', 'Planta de peletización Carajás', 'Accidente', 'Atrapamiento de brazo de técnico en banda transportadora durante mantenimiento no autorizado', 'Empleado', 'Grave', 'Procedimiento de bloqueo/etiquetado no seguido. Trabajo no autorizado. Supervisión insuficiente', 'Fractura múltiple brazo derecho. Trauma psicológico. Incapacidad 45 días', 'Urgencia hospitalaria', '24 horas en línea de peletización', 'Reforzar procedimiento LOTO. Capacitar en trabajos peligrosos. Implementar supervisión constante'),

-- Cerrejón - Incidentes Carbón
('2024-04-12', '13:10:00', 'Mina Cerrejón - Frente de carbón', 'Incidente', 'Incendio espontáneo en veta de carbón. Evacuación preventiva exitosa', 'Empleado', 'Moderada', 'Acumulación de gas metano. Temperatura elevada en veta. Monitoreo insuficiente', 'Exposición a humo. Estrés en personal. Parada operativa 12 horas', 'Primeros auxilios', '12 horas en frente afectado', 'Implementar monitoreo continuo de gases. Mejorar ventilación. Capacitar en respuesta incendios'),
('2024-04-25', '09:45:00', 'Taller mantenimiento Cerrejón', 'Accidente', 'Caída de técnico desde altura 3 metros durante reparación de grúa. No uso de arnés', 'Empleado', 'Grave', 'Falta de EPP anticaídas. Procedimiento trabajo en altura no seguido. Supervisión deficiente', 'Fractura columna vertebral. Trauma craneoencefálico leve. Incapacidad 90 días', 'Reanimación', '48 horas en taller', 'Implementar sistema anticaídas. Capacitar en trabajo en altura. Supervisión estricta'),

-- Salar de Atacama - Incidentes Específicos
('2024-05-28', '10:30:00', 'Pozas evaporación Salar de Atacama', 'Incidente', 'Resbalón de visitante en borde de poza de salmuera. Caída contenida por barandal', 'Visitante', 'Leve', 'Calzado inadecuado. Falta de atención. Barandal de protección efectivo', 'Susto y moretones menores. Interrupción visita técnica', 'Primeros auxilios', '30 minutos en área de visitas', 'Proveer calzado de seguridad a visitantes. Reforzar barandales. Capacitar guías'),
('2024-06-05', '14:20:00', 'Planta carbonato litio Salar de Atacama', 'Accidente', 'Exposición a polvo de carbonato de litio en área de empaque. Irritación respiratoria', 'Empleado', 'Moderada', 'Sistema de extracción localizada inoperativo. Mascarilla inadecuada', 'Irritación vías respiratorias. Conjuntivitis. Incapacidad 7 días', 'Se remite a ARL', '8 horas en área de empaque', 'Reparar sistema extracción. Proveer respiradores N100. Implementar monitoreo'),

-- Cobre Panama - Incidentes Climáticos
('2024-01-30', '15:45:00', 'Tajo Cobre Panama - Sector Colina', 'Incidente', 'Deslizamiento menor por lluvia torrencial. Material no alcanza equipos', 'Empleado', 'Leve', 'Lluvia extrema no prevista. Drenaje insuficiente. Talud saturado', 'Evacuación preventiva. Estrés en personal. Parada 6 horas', 'Primeros auxilios psicológicos', '6 horas en sector afectado', 'Mejorar sistema drenaje. Implementar alerta meteorológica. Revisar taludes post-lluvia'),
('2024-02-14', '08:00:00', 'Campamento Cobre Panama', 'Accidente', 'Descarga eléctrica en contratista durante instalación eléctrica', 'Contratista', 'Grave', 'Procedimiento bloqueo no aplicado. Cableado energizado. Falta de supervisión', 'Quemaduras eléctricas grado 2. Paro cardiorrespiratorio recuperado. Incapacidad 60 días', 'Reanimación', '12 horas en campamento', 'Implementar LOTO estricto. Capacitar contratistas. Supervisión constante'),

-- San Cristóbal - Incidentes Subterráneos
('2024-03-08', '23:30:00', 'Mina subterránea San Cristóbal - Nivel 450', 'Incidente', 'Falla en sistema de ventilación auxiliar. Evacuación preventiva', 'Empleado', 'Moderada', 'Falla en ventilador auxiliar. Mantenimiento preventivo inadecuado. Monitoreo insuficiente', 'Exposición breve a gases. Estrés en personal. Parada 18 horas', 'Primeros auxilios', '18 horas en nivel 450', 'Implementar ventilación redundante. Mantenimiento preventivo estricto. Monitoreo continuo'),
('2024-03-22', '04:15:00', 'Mina San Cristóbal - Galería principal', 'Accidente', 'Choque de LHD con pared de galería. Operador con latigazo cervical', 'Empleado', 'Moderada', 'Fatiga operador. Iluminación insuficiente. Exceso de velocidad', 'Latigazo cervical. Trauma psicológico. Incapacidad 15 días', 'Urgencia hospitalaria', '36 horas para reparaciones', 'Implementar limitador velocidad. Mejorar iluminación. Rotar operadores frecuentemente'),

-- Pueblo Viejo - Incidentes Ambientales
('2024-02-22', '12:00:00', 'Área de lixiviación Pueblo Viejo', 'Incidente', 'Derrame contenido en pila de lixiviación. Contención efectiva', 'Empleado', 'Leve', 'Sobrepresión en sistema de riego. Válvula de seguridad fallida', 'Contaminación suelo contenido. Parada preventiva. Estrés operacional', 'No requerida', '24 horas en pila afectada', 'Reemplazar válvulas críticas. Implementar monitoreo presión. Capacitar en respuesta'),
('2024-03-11', '16:30:00', 'Laboratorio Pueblo Viejo', 'Accidente', 'Explosión menor en digestión de muestras. Vidrio proyectado', 'Empleado', 'Moderada', 'Sobrecarga en digestión. Procedimiento no seguido. EPP incompleto', 'Cortes por vidrio. Quemaduras leves. Trauma acústico. Incapacidad 10 días', 'Se remite a ARL', '8 horas en laboratorio', 'Implementar procedimientos estrictos. EPP completo obligatorio. Capacitación reforzada'),

-- Carlin Trend - Incidentes Específicos
('2024-04-19', '10:45:00', 'Mina Carlin Trend - Área refractaria', 'Incidente', 'Exposición a arsénico en aire sobre límite permisible', 'Empleado', 'Leve', 'Sistema de ventilación inadecuado. Monitoreo insuficiente', 'Exposición controlada. Estrés en personal. Parada preventiva', 'Primeros auxilios', '12 horas en área afectada', 'Mejorar ventilación. Implementar monitoreo continuo. Rotar personal'),
('2024-05-02', '14:00:00', 'Planta Carlin Trend - Área mercurio', 'Accidente', 'Intoxicación por vapores de mercurio durante limpieza', 'Empleado', 'Grave', 'EPP inadecuado. Procedimiento no seguido. Ventilación insuficiente', 'Intoxicación mercurial. Daño renal. Incapacidad 75 días', 'Urgencia hospitalaria', '48 horas en área mercurio', 'Proveer EPP específico. Implementar ventilación forzada. Capacitar en riesgos mercurio'),

-- Collahuasi - Incidentes Altura
('2024-01-19', '09:30:00', 'Tajo Collahuasi - Talud 350m', 'Incidente', 'Caída de herramienta desde altura. Área evacuada preventivamente', 'Empleado', 'Leve', 'Procedimiento trabajo en altura no seguido. Herramienta no asegurada', 'Daño material menor. Estrés en personal base', 'No requerida', '2 horas en base talud', 'Implementar sistema de sujeción herramientas. Capacitar en trabajo altura. Delimitar áreas'),
('2024-02-02', '17:20:00', 'Planta Collahuasi - Estructura elevada', 'Accidente', 'Caída de inspector durante evaluación de estructura. Arnés detuvo caída', 'Inspector', 'Moderada', 'Punto de anclaje deficiente. Inspección pre-trabajo inadecuada', 'Lesiones por arnés. Trauma psicológico. Moretones extensos. Incapacidad 20 días', 'Urgencia hospitalaria', '6 horas en estructura', 'Certificar puntos anclaje. Inspección pre-trabajo estricta. Supervisión especializada'),

-- El Teniente - Incidentes Subterráneos Profundos
('2024-01-29', '03:45:00', 'Mina El Teniente - Nivel 1200', 'Incidente', 'Microsismo grado 2.5. Evacuación preventiva exitosa', 'Empleado', 'Leve', 'Evento geológico natural. Sistema de alerta funcionó correctamente', 'Estrés en personal. Parada operativa 8 horas. Daños menores infraestructura', 'Primeros auxilios psicológicos', '8 horas en nivel 1200', 'Mantener sistema alerta sísmica. Capacitar en respuesta sismos. Reforzar infraestructura'),
('2024-02-15', '21:30:00', 'El Teniente - Chimenea ventilación', 'Accidente', 'Caída de roca en chimenea durante mantenimiento. Impacto en andamio', 'Empleado', 'Grave', 'Estabilidad roca no verificada. Procedimiento no seguido', 'Fractura pierna. Trauma múltiple. Incapacidad 120 días', 'Reanimación', '72 horas en chimenea', 'Verificación estabilidad pre-trabajo. Andamios certificados. Supervisión especializada'),

-- Fresnillo - Incidentes Plata
('2024-02-16', '11:15:00', 'Mina Fresnillo - Veta principal', 'Incidente', 'Inundación menor por filtración agua. Bombeo exitoso', 'Empleado', 'Leve', 'Filtración no detectada. Sistema bombeo insuficiente', 'Daño equipos menores. Parada operativa 6 horas. Estrés personal', 'No requerida', '6 horas en veta afectada', 'Implementar monitoreo humedad. Reforzar sistema bombeo. Capacitar en respuesta inundaciones'),
('2024-03-04', '15:50:00', 'Planta Fresnillo - Área fundición', 'Accidente', 'Quemadura por plata fundida en brazo de operador', 'Empleado', 'Moderada', 'EPP inadecuado. Procedimiento no seguido. Distracción', 'Quemaduras grado 2 en brazo. Incapacidad 25 días. Trauma psicológico', 'Se remite a ARL', '12 horas en área fundición', 'Proveer EPP específico fundición. Implementar procedimientos estrictos. Capacitar en riesgos'),

-- Pilbara - Incidentes Hierro
('2024-03-14', '13:30:00', 'Mina Pilbara - Área separación magnética', 'Incidente', 'Fallo en sistema magnético. Parada no planificada', 'Empleado', 'Leve', 'Sobrecarga eléctrica. Mantenimiento preventivo insuficiente', 'Pérdida producción. Estrés operacional. Daños menores equipos', 'No requerida', '10 horas en planta concentración', 'Implementar mantenimiento predictivo. Reforzar sistema eléctrico. Capacitar operadores'),
('2024-03-29', '08:45:00', 'Pilbara - Línea transporte mineral', 'Accidente', 'Atrapamiento en cinta transportadora durante limpieza', 'Contratista', 'Fatal', 'Procedimiento LOTO no seguido. Trabajo no autorizado. Supervisión nula', 'Fallecimiento por aplastamiento. Trauma equipo respuesta. Parada operativa 7 días', 'Reanimación', '168 horas en línea transporte', 'Implementar LOTO estricto. Supervisión constante contratistas. Capacitar en riesgos atrapamiento'),

-- Goro - Incidentes Níquel
('2024-04-20', '09:15:00', 'Planta Goro - Área lixiviación ácida', 'Incidente', 'Fuga ácido sulfúrico en línea proceso. Contención exitosa', 'Empleado', 'Leve', 'Corrosión en tubería. Inspección visual insuficiente', 'Exposición mínima vapores. Parada preventiva. Estrés operacional', 'Primeros auxilios', '18 horas en área lixiviación', 'Implementar inspección ultrasonido. Reemplazar tuberías críticas. Capacitar en respuesta fugas'),
('2024-05-07', '14:30:00', 'Goro - Área extracción por solventes', 'Accidente', 'Intoxicación por diluyente orgánico. Exposición prolongada', 'Empleado', 'Grave', 'Ventilación insuficiente. EPP inadecuado. Monitoreo atmosférico fallido', 'Daño hepático. Neuropatía periférica. Incapacidad 90 días', 'Urgencia hospitalaria', '36 horas en área SX', 'Implementar ventilación forzada. Proveer EPP específico. Monitoreo atmosférico continuo'),

-- Mir - Incidentes Diamantes
('2024-05-16', '10:00:00', 'Mina Mir - Planta concentración', 'Incidente', 'Atoro en trituradora primaria. Parada no planificada', 'Empleado', 'Leve', 'Mineral con arcilla no detectado. Procedimiento alimentación no seguido', 'Daños menores equipos. Pérdida producción 8 horas. Estrés operacional', 'No requerida', '8 horas en trituración primaria', 'Implementar control alimentación. Capacitar en procedimientos. Mejorar caracterización mineral'),
('2024-05-30', '16:20:00', 'Mir - Área clasificación diamantes', 'Accidente', 'Corte profundo en mano con herramienta de clasificación', 'Empleado', 'Moderada', 'Herramienta inadecuada. Falta de guantes de protección. Procedimiento no seguido', 'Corte profundo mano derecha. Daño tendones. Incapacidad 30 días', 'Urgencia hospitalaria', '4 horas en área clasificación', 'Proveer herramientas seguras. Guantes de protección obligatorios. Capacitar en uso herramientas'),

-- Greenbushes - Incidentes Litio
('2024-05-26', '11:45:00', 'Planta Greenbushes - Molino espodumeno', 'Incidente', 'Fuga de polvo de espodumeno en área molienda. Exposición controlada', 'Empleado', 'Leve', 'Sello desgastado en molino. Mantenimiento preventivo atrasado', 'Exposición respiratoria mínima. Parada preventiva. Estrés operacional', 'Primeros auxilios', '6 horas en molienda', 'Reemplazar sellos críticos. Implementar mantenimiento predictivo. Capacitar en riesgos polvo'),
('2024-06-09', '13:15:00', 'Greenbushes - Área flotación', 'Accidente', 'Resbalón en piso mojado con reactivos. Golpe en cabeza', 'Empleado', 'Moderada', 'Piso resbaladizo no señalizado. Calzado inadecuado. Falta de atención', 'Conmoción cerebral. Moretones múltiples. Incapacidad 18 días', 'Urgencia hospitalaria', '3 horas en área flotación', 'Implementar pisos antideslizantes. Señalización adecuada. Calzado de seguridad obligatorio'),

-- Witwatersrand - Incidentes Profundos
('2024-04-23', '23:45:00', 'Mina Witwatersrand - Nivel 2400', 'Incidente', 'Aumento temperatura a 38°C. Evacuación preventiva', 'Empleado', 'Leve', 'Falla en sistema refrigeración. Monitoreo térmico insuficiente', 'Estrés térmico leve. Parada operativa 12 horas', 'Primeros auxilios', '12 horas en nivel 2400', 'Reparar sistema refrigeración. Implementar monitoreo térmico continuo. Rotar personal'),
('2024-05-14', '02:30:00', 'Witwatersrand - Frente de trabajo', 'Accidente', 'Exposición a radiación gamma sobre límite. Detección tardía', 'Empleado', 'Grave', 'Monitoreo radiación insuficiente. EPP inadecuado. Procedimiento no seguido', 'Exposición radiación significativa. Daño celular. Incapacidad 180 días', 'Se remite a ARL', '48 horas en frente afectado', 'Implementar dosímetros personales. Monitoreo continuo. EPP específico radiación'),

-- Incidentes Generales Varios
('2024-01-14', '12:00:00', 'Campamento Escondida - Comedor', 'Incidente', 'Incendio menor en cocina. Extinguido con extintor', 'Empleado', 'Leve', 'Aceite sobrecalentado. Falta de atención cocinero', 'Susto personal. Daños menores cocina. Interrupción servicio alimentación', 'No requerida', '4 horas en comedor', 'Capacitar en uso extintores. Implementar procedimiento cocina. Mantenimiento equipos cocina'),
('2024-02-11', '18:20:00', 'Taller mantenimiento Yanacocha', 'Accidente', 'Proyección de partícula metálica durante esmerilado. Impacto en ojo', 'Empleado', 'Moderada', 'Falta de protección ocular. Procedimiento no seguido', 'Lesión ocular. Pérdida visión temporal. Incapacidad 35 días', 'Urgencia hospitalaria', '2 horas en taller', 'Protección ocular obligatoria. Capacitar en riesgos esmerilado. Supervisión constante'),
('2024-03-17', '09:10:00', 'Oficinas administrativas Carajás', 'Incidente', 'Caída de visitante en escalera. Moretones menores', 'Visitante', 'Leve', 'Calzado inadecuado. Falta de atención. Escalera en buen estado', 'Moretones. Susto. Interrupción visita', 'Primeros auxilios', '15 minutos en oficinas', 'Señalización adecuada. Acompañamiento visitantes. Calzado adecuado recomendado'),
('2024-04-08', '14:50:00', 'Laboratorio Cerrejón', 'Accidente', 'Intoxicación por monóxido carbono durante análisis carbón', 'Empleado', 'Grave', 'Ventilación insuficiente. Equipo analítico defectuoso', 'Intoxicación CO. Daño cerebral leve. Incapacidad 60 días', 'Reanimación', '24 horas en laboratorio', 'Implementar ventilación forzada. Mantenimiento equipos estricto. Monitoreo gases continuo'),
('2024-05-19', '07:30:00', 'Patio de equipos Salar de Atacama', 'Incidente', 'Colisión menor entre vehículos de servicio en estacionamiento', 'Empleado', 'Leve', 'Exceso de velocidad. Falta de atención. Visibilidad reducida amanecer', 'Daños menores vehículos. Estrés conductores', 'No requerida', '1 hora en patio equipos', 'Implementar límites velocidad. Mejorar iluminación. Capacitar en conducción defensiva');

SELECT * FROM incidentes_accidentes;

SELECT * FROM voladuras;