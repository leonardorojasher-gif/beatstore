-- Datos de prueba de BeatStore generados con el generador ficticio de pruebas/rendimiento.py
-- 60 beats, 240 licencias, 16 usuarios (clave de todas las cuentas: ClaveSegura2026) y 40 órdenes pagadas.
-- Cargar en una base vacía:  sqlite3 prueba.db < pruebas/datos_prueba.sql

BEGIN TRANSACTION;
CREATE TABLE auditoria (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    fecha       TEXT NOT NULL,
    usuario_id  INTEGER,
    evento      TEXT NOT NULL,
    detalle     TEXT,
    ip          TEXT
);
CREATE TABLE beats (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    titulo           TEXT NOT NULL,
    genero           TEXT NOT NULL,
    bpm              INTEGER NOT NULL CHECK (bpm BETWEEN 40 AND 250),
    tonalidad        TEXT NOT NULL,
    mood             TEXT NOT NULL,
    estado           TEXT NOT NULL DEFAULT 'PUBLICADO'
                     CHECK (estado IN ('PUBLICADO', 'OCULTO', 'VENDIDO_EXCLUSIVO')),
    archivo_master   TEXT NOT NULL,   -- WAV privado
    archivo_mp3      TEXT NOT NULL,   -- MP3 sin tag (licencia básica)
    archivo_stems    TEXT,            -- ZIP con pistas separadas (opcional)
    archivo_preview  TEXT NOT NULL,   -- MP3 con tag (público)
    creado_en        TEXT NOT NULL
);
INSERT INTO "beats" VALUES(1,'Luna cielo 551','Drill',96,'Do# menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(2,'Vibra trap 317','Trap',168,'La menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(3,'Ritmo diamante 93','R&B',134,'Si bemol menor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(4,'Fuego diamante 519','Boom bap',122,'Si mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(5,'Lágrimas diamante 578','R&B',125,'Sol# menor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(6,'Trap oro 785','Reggaetón',164,'Do menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(7,'Viaje calor 106','Boom bap',114,'Fa# menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(8,'Sombra oro 871','Trap',140,'Do# menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(9,'Sombra cielo 258','Boom bap',111,'Sol menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(10,'Vibra viaje 716','R&B',163,'Si mayor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(11,'Neón perreo 852','Drill',61,'Do menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(12,'Vibra flow 984','R&B',162,'Sol# menor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(13,'Ciudad neón 267','R&B',119,'Sol# menor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(14,'Diamante cielo 680','Trap',166,'Sol menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(15,'Ritmo fuego 449','Boom bap',93,'Do# menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(16,'Diamante sombra 963','Trap',143,'Sol mayor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(17,'Ciudad fuego 200','R&B',78,'Do# menor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(18,'Luna noche 463','Boom bap',129,'Re mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(19,'Neón oro 124','Boom bap',65,'Si bemol menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(20,'Calor vibra 366','Reggaetón',60,'La mayor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(21,'Trap trap 788','R&B',148,'Mi mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(22,'Oro sombra 603','Reggaetón',136,'Sol# menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(23,'Luna diamante 685','Reggaetón',77,'Sol menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(24,'Diamante humo 828','Reggaetón',126,'Fa mayor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(25,'Noche fuego 399','Trap',66,'La menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(26,'Ciudad noche 27','Boom bap',120,'La mayor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(27,'Perreo ritmo 334','Trap',123,'Do# menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(28,'Flow sueño 158','Boom bap',126,'Fa mayor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(29,'Flow frío 470','Boom bap',89,'Re mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(30,'Humo calle 201','Reggaetón',65,'Si bemol menor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(31,'Ritmo vibra 194','R&B',151,'Do mayor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(32,'Vibra viaje 224','Boom bap',77,'Mi menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(33,'Sueño humo 280','R&B',128,'Si menor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(34,'Humo perreo 192','Drill',82,'Sol mayor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(35,'Sombra diamante 295','R&B',82,'La mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(36,'Sombra ritmo 123','Boom bap',161,'Sol# menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(37,'Fuego neón 237','Trap',71,'Do# menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(38,'Frío diamante 559','Reggaetón',63,'La menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(39,'Ciudad cielo 704','Boom bap',161,'Si bemol menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(40,'Fuego flow 734','Drill',131,'Fa mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(41,'Perreo trap 275','Boom bap',76,'Re menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(42,'Fuego diamante 176','Trap',147,'Do menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(43,'Sueño vibra 646','Trap',124,'La mayor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(44,'Trap luna 299','Drill',80,'Sol mayor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(45,'Luna noche 422','Drill',113,'Do mayor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(46,'Fuego oro 24','Drill',75,'Re menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(47,'Cielo trap 959','Drill',100,'Do# menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(48,'Vibra vibra 732','Boom bap',64,'Si mayor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(49,'Flow neón 609','R&B',114,'Re menor','Chill','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(50,'Ciudad viaje 698','Drill',109,'Sol menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(51,'Calle diamante 900','Trap',96,'La mayor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(52,'Fuego perreo 787','R&B',100,'Do mayor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(53,'Frío neón 575','Trap',152,'Re menor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(54,'Flow fuego 122','Trap',76,'Sol# menor','Bailable','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(55,'Flow vibra 997','Drill',63,'Si menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(56,'Barrio ciudad 426','R&B',108,'Fa menor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(57,'Calor oro 794','Reggaetón',83,'Si bemol menor','Oscuro','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(58,'Calor cielo 701','Boom bap',110,'Sol mayor','Melódico','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(59,'Oro noche 17','Drill',129,'Fa# menor','Triste','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
INSERT INTO "beats" VALUES(60,'Lágrimas frío 142','Boom bap',71,'Mi menor','Agresivo','PUBLICADO','masters/x.wav','mp3/x.mp3','stems/x.zip','previews/x.mp3','2026-12-04T15:27:19+00:00');
CREATE TABLE correos (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    fecha         TEXT NOT NULL,
    destinatario  TEXT NOT NULL,
    asunto        TEXT NOT NULL,
    cuerpo        TEXT NOT NULL,
    adjuntos      TEXT
);
CREATE TABLE detalle_orden (
    id                 INTEGER PRIMARY KEY AUTOINCREMENT,
    orden_id           INTEGER NOT NULL REFERENCES ordenes(id),
    licencia_beat_id   INTEGER NOT NULL REFERENCES licencias_beat(id),
    beat_id            INTEGER NOT NULL REFERENCES beats(id),
    tipo               TEXT NOT NULL REFERENCES tipos_licencia(codigo),
    precio             INTEGER NOT NULL,
    contrato_archivo   TEXT,
    contrato_codigo    TEXT,
    contrato_sha256    TEXT
);
INSERT INTO "detalle_orden" VALUES(1,1,11,3,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(2,2,223,56,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(3,3,210,53,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(4,4,87,22,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(5,5,135,34,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(6,6,81,21,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(7,7,169,43,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(8,8,161,41,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(9,9,121,31,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(10,10,59,15,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(11,11,129,33,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(12,12,239,60,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(13,13,230,58,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(14,14,182,46,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(15,15,201,51,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(16,16,142,36,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(17,17,85,22,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(18,18,94,24,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(19,19,119,30,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(20,20,119,30,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(21,21,206,52,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(22,22,231,58,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(23,23,150,38,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(24,24,49,13,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(25,25,162,41,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(26,26,38,10,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(27,27,229,58,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(28,28,91,23,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(29,29,178,45,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(30,30,201,51,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(31,31,161,41,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(32,32,22,6,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(33,33,95,24,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(34,34,186,47,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(35,35,35,9,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(36,36,189,48,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(37,37,229,58,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(38,38,137,35,'BASICA',15000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(39,39,219,55,'STEMS',60000,'contratos/x.pdf','BS-X','x');
INSERT INTO "detalle_orden" VALUES(40,40,150,38,'PREMIUM',30000,'contratos/x.pdf','BS-X','x');
CREATE TABLE enlaces_descarga (
    id             INTEGER PRIMARY KEY AUTOINCREMENT,
    detalle_id     INTEGER NOT NULL REFERENCES detalle_orden(id),
    token_hash     TEXT NOT NULL UNIQUE,   -- se guarda solo el hash del token
    expira_en      TEXT NOT NULL,
    descargas      INTEGER NOT NULL DEFAULT 0,
    max_descargas  INTEGER NOT NULL,
    creado_en      TEXT NOT NULL
);
CREATE TABLE licencias_beat (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    beat_id  INTEGER NOT NULL REFERENCES beats(id),
    tipo     TEXT NOT NULL REFERENCES tipos_licencia(codigo),
    precio   INTEGER NOT NULL CHECK (precio > 0),
    activa   INTEGER NOT NULL DEFAULT 1,
    UNIQUE (beat_id, tipo)
);
INSERT INTO "licencias_beat" VALUES(1,1,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(2,1,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(3,1,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(4,1,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(5,2,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(6,2,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(7,2,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(8,2,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(9,3,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(10,3,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(11,3,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(12,3,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(13,4,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(14,4,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(15,4,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(16,4,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(17,5,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(18,5,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(19,5,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(20,5,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(21,6,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(22,6,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(23,6,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(24,6,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(25,7,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(26,7,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(27,7,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(28,7,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(29,8,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(30,8,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(31,8,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(32,8,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(33,9,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(34,9,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(35,9,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(36,9,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(37,10,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(38,10,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(39,10,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(40,10,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(41,11,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(42,11,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(43,11,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(44,11,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(45,12,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(46,12,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(47,12,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(48,12,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(49,13,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(50,13,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(51,13,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(52,13,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(53,14,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(54,14,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(55,14,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(56,14,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(57,15,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(58,15,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(59,15,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(60,15,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(61,16,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(62,16,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(63,16,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(64,16,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(65,17,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(66,17,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(67,17,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(68,17,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(69,18,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(70,18,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(71,18,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(72,18,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(73,19,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(74,19,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(75,19,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(76,19,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(77,20,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(78,20,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(79,20,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(80,20,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(81,21,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(82,21,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(83,21,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(84,21,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(85,22,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(86,22,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(87,22,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(88,22,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(89,23,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(90,23,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(91,23,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(92,23,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(93,24,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(94,24,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(95,24,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(96,24,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(97,25,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(98,25,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(99,25,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(100,25,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(101,26,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(102,26,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(103,26,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(104,26,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(105,27,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(106,27,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(107,27,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(108,27,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(109,28,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(110,28,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(111,28,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(112,28,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(113,29,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(114,29,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(115,29,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(116,29,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(117,30,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(118,30,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(119,30,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(120,30,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(121,31,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(122,31,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(123,31,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(124,31,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(125,32,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(126,32,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(127,32,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(128,32,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(129,33,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(130,33,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(131,33,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(132,33,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(133,34,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(134,34,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(135,34,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(136,34,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(137,35,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(138,35,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(139,35,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(140,35,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(141,36,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(142,36,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(143,36,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(144,36,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(145,37,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(146,37,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(147,37,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(148,37,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(149,38,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(150,38,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(151,38,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(152,38,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(153,39,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(154,39,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(155,39,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(156,39,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(157,40,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(158,40,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(159,40,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(160,40,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(161,41,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(162,41,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(163,41,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(164,41,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(165,42,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(166,42,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(167,42,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(168,42,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(169,43,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(170,43,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(171,43,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(172,43,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(173,44,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(174,44,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(175,44,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(176,44,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(177,45,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(178,45,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(179,45,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(180,45,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(181,46,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(182,46,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(183,46,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(184,46,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(185,47,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(186,47,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(187,47,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(188,47,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(189,48,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(190,48,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(191,48,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(192,48,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(193,49,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(194,49,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(195,49,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(196,49,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(197,50,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(198,50,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(199,50,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(200,50,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(201,51,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(202,51,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(203,51,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(204,51,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(205,52,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(206,52,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(207,52,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(208,52,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(209,53,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(210,53,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(211,53,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(212,53,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(213,54,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(214,54,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(215,54,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(216,54,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(217,55,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(218,55,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(219,55,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(220,55,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(221,56,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(222,56,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(223,56,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(224,56,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(225,57,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(226,57,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(227,57,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(228,57,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(229,58,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(230,58,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(231,58,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(232,58,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(233,59,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(234,59,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(235,59,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(236,59,'EXCLUSIVA',250000,1);
INSERT INTO "licencias_beat" VALUES(237,60,'BASICA',15000,1);
INSERT INTO "licencias_beat" VALUES(238,60,'PREMIUM',30000,1);
INSERT INTO "licencias_beat" VALUES(239,60,'STEMS',60000,1);
INSERT INTO "licencias_beat" VALUES(240,60,'EXCLUSIVA',250000,1);
CREATE TABLE ordenes (
    id                   INTEGER PRIMARY KEY AUTOINCREMENT,
    usuario_id           INTEGER NOT NULL REFERENCES usuarios(id),
    estado               TEXT NOT NULL DEFAULT 'PENDIENTE'
                         CHECK (estado IN ('PENDIENTE', 'PAGADA', 'RECHAZADA', 'ANULADA')),
    total                INTEGER NOT NULL CHECK (total > 0),
    token_pasarela       TEXT UNIQUE,
    codigo_autorizacion  TEXT,
    motivo               TEXT,
    creada_en            TEXT NOT NULL,
    pagada_en            TEXT
);
INSERT INTO "ordenes" VALUES(1,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(2,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(3,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(4,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(5,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(6,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(7,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(8,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(9,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(10,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(11,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(12,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(13,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(14,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(15,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(16,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(17,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(18,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(19,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(20,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(21,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(22,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(23,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(24,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(25,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(26,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(27,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(28,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(29,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(30,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(31,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(32,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(33,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(34,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(35,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(36,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(37,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(38,2,'PAGADA',15000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(39,2,'PAGADA',60000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "ordenes" VALUES(40,2,'PAGADA',30000,NULL,'123456',NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
CREATE TABLE sandbox_transacciones (
    token        TEXT PRIMARY KEY,
    orden_id     INTEGER NOT NULL,
    monto        INTEGER NOT NULL,
    estado       TEXT NOT NULL DEFAULT 'INICIADA'
                 CHECK (estado IN ('INICIADA', 'AUTORIZADA', 'RECHAZADA', 'CONFIRMADA', 'ANULADA')),
    url_retorno  TEXT NOT NULL,
    creada_en    TEXT NOT NULL
);
CREATE TABLE tipos_licencia (
    codigo                  TEXT PRIMARY KEY,
    nombre                  TEXT NOT NULL,
    archivos                TEXT NOT NULL,
    limite_reproducciones   TEXT NOT NULL,
    monetizacion            TEXT NOT NULL,
    plataformas             TEXT NOT NULL DEFAULT '',
    es_exclusiva            INTEGER NOT NULL DEFAULT 0,
    orden                   INTEGER NOT NULL
);
INSERT INTO "tipos_licencia" VALUES('BASICA','Básica','MP3 sin tag','50.000 reproducciones','No monetiza en YouTube','Sí, hasta el límite de reproducciones',0,1);
INSERT INTO "tipos_licencia" VALUES('PREMIUM','Premium','WAV sin tag','500.000 reproducciones','Monetiza en YouTube','Sí, hasta el límite de reproducciones',0,2);
INSERT INTO "tipos_licencia" VALUES('STEMS','Stems','WAV y pistas separadas (stems)','Ilimitadas','Monetiza en YouTube','Sí, sin límite',0,3);
INSERT INTO "tipos_licencia" VALUES('EXCLUSIVA','Exclusiva','WAV, stems y derechos exclusivos','Ilimitadas','Monetiza en YouTube','Sí, sin límite',1,4);
CREATE TABLE usuarios (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre              TEXT NOT NULL,
    email               TEXT NOT NULL UNIQUE COLLATE NOCASE,
    password_hash       TEXT NOT NULL,
    rol                 TEXT NOT NULL CHECK (rol IN ('ARTISTA', 'PRODUCTOR')),
    intentos_fallidos   INTEGER NOT NULL DEFAULT 0,
    bloqueado_hasta     TEXT,
    acepta_terminos_en  TEXT NOT NULL,
    creado_en           TEXT NOT NULL
);
INSERT INTO "usuarios" VALUES(1,'Productor','productor@beatstore.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','PRODUCTOR',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(2,'Matías Morales','artista0@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(3,'Trinidad Araya','artista1@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(4,'Matías Silva','artista2@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(5,'Diego Fuentes','artista3@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(6,'Diego Torres','artista4@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(7,'Josefa Silva','artista5@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(8,'Valentina Rojas','artista6@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(9,'Matías Sepúlveda','artista7@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(10,'Matías Hernández','artista8@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(11,'Valentina Torres','artista9@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(12,'Antonella Contreras','artista10@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(13,'Martina Martínez','artista11@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(14,'Joaquín Rodríguez','artista12@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(15,'Martina Araya','artista13@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
INSERT INTO "usuarios" VALUES(16,'Camila Morales','artista14@ficticio.cl','scrypt:32768:8:1$Kqy6w563ihjHrG1r$754852e9e74e7ec6cf37b200004c0db50e9ccd66a2d543c4983a596de785a49b8c3b5065affcae0b9288ccbb80ac93e581894993907a5bd9c63a95a549847cff','ARTISTA',0,NULL,'2026-12-04T15:27:19+00:00','2026-12-04T15:27:19+00:00');
CREATE INDEX idx_beats_estado ON beats(estado);
CREATE INDEX idx_ordenes_usuario ON ordenes(usuario_id);
CREATE INDEX idx_auditoria_fecha ON auditoria(fecha);
CREATE INDEX idx_beats_listado ON beats(estado, creado_en, id);
CREATE INDEX idx_beats_genero_bpm ON beats(estado, genero, bpm);
CREATE INDEX idx_licencias_activas ON licencias_beat(beat_id, activa, precio);
CREATE INDEX idx_ordenes_estado_fecha ON ordenes(estado, pagada_en);
CREATE INDEX idx_detalle_orden ON detalle_orden(orden_id);
CREATE INDEX idx_detalle_beat ON detalle_orden(beat_id);
CREATE INDEX idx_enlaces_detalle ON enlaces_descarga(detalle_id);
DELETE FROM "sqlite_sequence";
COMMIT;
