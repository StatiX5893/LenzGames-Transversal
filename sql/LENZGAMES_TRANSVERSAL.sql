-- LENZ Games | BDY1103 | Evaluacion Final Transversal
-- En una conexion con esquema vacio, ejecutar todo el archivo con F5.
-- En un esquema ya instalado, omitir la seccion 2 y los CREATE TABLE
-- de las tablas que existan. Crear primero las tablas pendientes de la seccion 1.
-- Luego ejecutar desde la seccion 3 hasta el final con F5.
-- Ejecutar con una sesion sin cambios pendientes.

SET SERVEROUTPUT ON

SELECT USER AS usuario_actual
FROM dual;

-- 1. Creacion de tablas
-- CATEGORIA
CREATE TABLE categoria (
    id_categoria NUMBER PRIMARY KEY,
    nombre VARCHAR2(60) NOT NULL UNIQUE
);

-- VIDEOJUEGO
CREATE TABLE videojuego (
    id_videojuego NUMBER PRIMARY KEY,
    id_categoria NUMBER NOT NULL,
    nombre VARCHAR2(100) NOT NULL,
    stock NUMBER DEFAULT 0 NOT NULL,
    stock_minimo NUMBER DEFAULT 0 NOT NULL,

    CONSTRAINT fk_videojuego_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria (id_categoria),

    CONSTRAINT ck_videojuego_stock
        CHECK (stock >= 0 AND stock = TRUNC(stock)),

    CONSTRAINT ck_videojuego_minimo
        CHECK (stock_minimo >= 0 AND stock_minimo = TRUNC(stock_minimo))
);

-- CLIENTE
CREATE TABLE cliente (
    id_cliente NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL
);

-- VENTA
CREATE TABLE venta (
    id_venta NUMBER PRIMARY KEY,
    id_cliente NUMBER NOT NULL,
    fecha DATE NOT NULL,

    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
);

-- DETALLE_VENTA
CREATE TABLE detalle_venta (
    id_venta NUMBER,
    id_videojuego NUMBER,
    cantidad NUMBER NOT NULL,
    precio_unitario NUMBER(12,2) NOT NULL,

    CONSTRAINT pk_detalle_venta
        PRIMARY KEY (id_venta, id_videojuego),

    CONSTRAINT fk_detalle_venta
        FOREIGN KEY (id_venta)
        REFERENCES venta (id_venta),

    CONSTRAINT fk_detalle_videojuego
        FOREIGN KEY (id_videojuego)
        REFERENCES videojuego (id_videojuego),

    CONSTRAINT ck_detalle_cantidad
        CHECK (cantidad > 0 AND cantidad = TRUNC(cantidad)),

    CONSTRAINT ck_detalle_precio
        CHECK (precio_unitario > 0)
);

-- AUDITORIA_STOCK
CREATE TABLE auditoria_stock (
    id_auditoria NUMBER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    id_videojuego NUMBER NOT NULL,
    stock_anterior NUMBER NOT NULL,
    stock_nuevo NUMBER NOT NULL,
    fecha_cambio TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    usuario VARCHAR2(128) NOT NULL
);

-- AUDITORIA_STOCK_SENTENCIA
CREATE TABLE auditoria_stock_sentencia (
    id_auditoria NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha_cambio TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    usuario VARCHAR2(128) NOT NULL
);

-- 2. Carga inicial para la demostracion
-- Ejecutar una sola vez en el esquema nuevo.
INSERT INTO categoria (id_categoria, nombre)
VALUES (1, 'Aventura');

INSERT INTO categoria (id_categoria, nombre)
VALUES (2, 'Deportes');

INSERT INTO videojuego
    (id_videojuego, id_categoria, nombre, stock, stock_minimo)
VALUES (1, 1, 'Isla Perdida', 2, 5);

INSERT INTO videojuego
    (id_videojuego, id_categoria, nombre, stock, stock_minimo)
VALUES (2, 1, 'Mundo Lunar', 8, 3);

INSERT INTO videojuego
    (id_videojuego, id_categoria, nombre, stock, stock_minimo)
VALUES (3, 2, 'Futbol Total', 1, 4);

INSERT INTO videojuego
    (id_videojuego, id_categoria, nombre, stock, stock_minimo)
VALUES (4, 2, 'Carrera Urbana', 10, 3);

INSERT INTO cliente (id_cliente, nombre)
VALUES (1, 'Ana Perez');

INSERT INTO cliente (id_cliente, nombre)
VALUES (2, 'Diego Soto');

INSERT INTO venta (id_venta, id_cliente, fecha)
VALUES (1, 1, DATE '2026-09-02');

INSERT INTO venta (id_venta, id_cliente, fecha)
VALUES (2, 2, DATE '2026-09-10');

INSERT INTO detalle_venta
    (id_venta, id_videojuego, cantidad, precio_unitario)
VALUES (1, 1, 2, 30000);

INSERT INTO detalle_venta
    (id_venta, id_videojuego, cantidad, precio_unitario)
VALUES (1, 3, 1, 45000);

INSERT INTO detalle_venta
    (id_venta, id_videojuego, cantidad, precio_unitario)
VALUES (2, 1, 1, 30000);

INSERT INTO detalle_venta
    (id_venta, id_videojuego, cantidad, precio_unitario)
VALUES (2, 2, 2, 25000);

COMMIT;

-- 3. Consultas, RECORD, VARRAY, cursores y excepciones
SELECT id_categoria, nombre
FROM categoria
ORDER BY id_categoria;

SELECT id_videojuego, id_categoria, nombre, stock, stock_minimo
FROM videojuego
ORDER BY id_videojuego;

SELECT id_cliente, nombre
FROM cliente
ORDER BY id_cliente;

SELECT id_venta,
       id_cliente,
       TO_CHAR(fecha, 'DD/MM/YYYY') AS fecha
FROM venta
ORDER BY id_venta;

-- Calculamos el importe de cada detalle
SELECT id_venta,
       id_videojuego,
       cantidad,
       precio_unitario,
       cantidad * precio_unitario AS subtotal
FROM detalle_venta
ORDER BY id_venta, id_videojuego;


---- Mostramos qué compró cada cliente y cuánto costó
SELECT v.id_venta,
       c.nombre AS cliente,
       j.nombre AS videojuego,
       d.cantidad,
       d.precio_unitario,
       d.cantidad * d.precio_unitario AS subtotal
FROM venta v
JOIN cliente c
    ON v.id_cliente = c.id_cliente
JOIN detalle_venta d
    ON v.id_venta = d.id_venta
JOIN videojuego j
    ON d.id_videojuego = j.id_videojuego
ORDER BY v.id_venta, j.id_videojuego;


-- Consultamos un videojuego y guardamos sus datos en un RECORD

DECLARE
    TYPE tipo_videojuego IS RECORD (
        nombre videojuego.nombre%TYPE,
        stock videojuego.stock%TYPE,
        stock_minimo videojuego.stock_minimo%TYPE
    );

    v_juego tipo_videojuego;
    v_id_videojuego videojuego.id_videojuego%TYPE := 99;
    e_id_invalido EXCEPTION;

BEGIN
    -- Validamos el identificador antes de consultar
    IF v_id_videojuego IS NULL OR v_id_videojuego <= 0 THEN
        RAISE e_id_invalido;
    END IF;

    SELECT nombre, stock, stock_minimo
    INTO v_juego
    FROM videojuego
    WHERE id_videojuego = v_id_videojuego;

    DBMS_OUTPUT.PUT_LINE('Videojuego: ' || v_juego.nombre);
    DBMS_OUTPUT.PUT_LINE('Stock actual: ' || v_juego.stock);
    DBMS_OUTPUT.PUT_LINE('Stock minimo: ' || v_juego.stock_minimo);

    IF v_juego.stock < v_juego.stock_minimo THEN
        DBMS_OUTPUT.PUT_LINE('Alerta: stock bajo. Se necesita reponer.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Stock suficiente.');
    END IF;

EXCEPTION
    WHEN e_id_invalido THEN
        DBMS_OUTPUT.PUT_LINE(
            'El identificador debe ser mayor que cero y no estar vacio.'
        );

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'No existe un videojuego con ese identificador.'
        );
END;
/

--VARRAY


DECLARE
    -- Definimos una lista con capacidad para dos mensajes
    TYPE tipo_alertas IS VARRAY(2) OF VARCHAR2(100);

    -- Creamos la lista con un mensaje inicial
    v_alertas tipo_alertas := tipo_alertas('Stock bajo');

BEGIN
    DBMS_OUTPUT.PUT_LINE('Primera alerta: ' || v_alertas(1));
    DBMS_OUTPUT.PUT_LINE('Cantidad de alertas: ' || v_alertas.COUNT);
END;
/

--Ahora agregaremos un segundo mensaje al VARRAY para aprender a ampliar la lista.

DECLARE
    TYPE tipo_alertas IS VARRAY(2) OF VARCHAR2(100);

    v_alertas tipo_alertas := tipo_alertas('Stock bajo');

BEGIN
    -- Agregamos una posición a la lista
    v_alertas.EXTEND;

    -- Guardamos un mensaje en la nueva posición
    v_alertas(2) := 'Producto agotado';

    -- Mostramos todos los mensajes de la lista
    FOR i IN 1..v_alertas.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Alerta ' || i || ': ' || v_alertas(i));
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Cantidad de alertas: ' || v_alertas.COUNT);
END;
/


--Ahora uniremos RECORD y VARRAY: consultaremos un videojuego y agregaremos alertas según su stock.

DECLARE
    -- Estructura para los datos del videojuego
    TYPE tipo_videojuego IS RECORD (
        nombre videojuego.nombre%TYPE,
        stock videojuego.stock%TYPE,
        stock_minimo videojuego.stock_minimo%TYPE
    );

    v_juego tipo_videojuego;

    -- Lista inicialmente vacía, con capacidad para dos alertas
    TYPE tipo_alertas IS VARRAY(2) OF VARCHAR2(100);
    v_alertas tipo_alertas := tipo_alertas();

BEGIN
    SELECT nombre, stock, stock_minimo
    INTO v_juego
    FROM videojuego
    WHERE id_videojuego = 2;

    IF v_juego.stock < v_juego.stock_minimo THEN
        v_alertas.EXTEND;
        v_alertas(v_alertas.COUNT) := 'Stock bajo: se necesita reponer.';
    END IF;

    IF v_juego.stock = 0 THEN
        v_alertas.EXTEND;
        v_alertas(v_alertas.COUNT) := 'Producto agotado.';
    END IF;

    DBMS_OUTPUT.PUT_LINE('Videojuego: ' || v_juego.nombre);
    DBMS_OUTPUT.PUT_LINE('Stock actual: ' || v_juego.stock);

    IF v_alertas.COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Sin alertas de stock.');
    ELSE
        FOR i IN 1..v_alertas.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(v_alertas(i));
        END LOOP;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No existe el videojuego solicitado.');
END;
/


--uso de cursor sin paremetros

DECLARE
    -- Definimos la consulta del cursor
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    -- Variables que recibirán cada fila
    v_id_categoria categoria.id_categoria%TYPE;
    v_nombre_categoria categoria.nombre%TYPE;

BEGIN
    OPEN c_categorias;

    LOOP
        FETCH c_categorias
        INTO v_id_categoria, v_nombre_categoria;

        EXIT WHEN c_categorias%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            'Categoria ' || v_id_categoria || ': ' || v_nombre_categoria
        );
    END LOOP;

    CLOSE c_categorias;
END;
/

--uso de cursor con paremetros

DECLARE
    -- El cursor recibe el identificador de una categoría
    CURSOR c_videojuegos (
        p_categoria categoria.id_categoria%TYPE
    ) IS
        SELECT nombre, stock
        FROM videojuego
        WHERE id_categoria = p_categoria
        ORDER BY id_videojuego;

    v_nombre videojuego.nombre%TYPE;
    v_stock videojuego.stock%TYPE;

BEGIN
    -- Consultamos la categoría 1: Aventura
    OPEN c_videojuegos(1);

    LOOP
        FETCH c_videojuegos INTO v_nombre, v_stock;

        EXIT WHEN c_videojuegos%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            'Videojuego: ' || v_nombre || ' | Stock: ' || v_stock
        );
    END LOOP;

    CLOSE c_videojuegos;
END;
/

--union los dos cursores mediante ciclos anidados

DECLARE
    -- Cursor sin parámetros: recorre las categorías
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    -- Cursor con parámetro: consulta los juegos de una categoría
    CURSOR c_videojuegos (
        p_categoria categoria.id_categoria%TYPE
    ) IS
        SELECT nombre, stock
        FROM videojuego
        WHERE id_categoria = p_categoria
        ORDER BY id_videojuego;

    v_id_categoria categoria.id_categoria%TYPE;
    v_categoria categoria.nombre%TYPE;
    v_videojuego videojuego.nombre%TYPE;
    v_stock videojuego.stock%TYPE;

BEGIN
    OPEN c_categorias;

    LOOP
        FETCH c_categorias INTO v_id_categoria, v_categoria;
        EXIT WHEN c_categorias%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Categoria: ' || v_categoria);

        -- Usamos el identificador de la categoría actual
        OPEN c_videojuegos(v_id_categoria);

        LOOP
            FETCH c_videojuegos INTO v_videojuego, v_stock;
            EXIT WHEN c_videojuegos%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(
                '  Videojuego: ' || v_videojuego ||
                ' | Stock: ' || v_stock
            );
        END LOOP;

        CLOSE c_videojuegos;
    END LOOP;

    CLOSE c_categorias;
END;
/

--AGREGAR CONTADOR

DECLARE
    -- Cursor sin parámetros: recorre las categorías
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    -- Cursor con parámetro: consulta los juegos de una categoría
    CURSOR c_videojuegos (
        p_categoria categoria.id_categoria%TYPE
    ) IS
        SELECT nombre, stock
        FROM videojuego
        WHERE id_categoria = p_categoria
        ORDER BY id_videojuego;

    v_id_categoria categoria.id_categoria%TYPE;
    v_categoria categoria.nombre%TYPE;
    v_videojuego videojuego.nombre%TYPE;
    v_stock videojuego.stock%TYPE;

    -- Declaramos el contador antes de BEGIN
    v_cantidad_juegos NUMBER := 0;

BEGIN
    OPEN c_categorias;

    LOOP
        FETCH c_categorias INTO v_id_categoria, v_categoria;
        EXIT WHEN c_categorias%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Categoria: ' || v_categoria);

        -- Reiniciamos el contador para esta categoría
        v_cantidad_juegos := 0;

        OPEN c_videojuegos(v_id_categoria);

        LOOP
            FETCH c_videojuegos INTO v_videojuego, v_stock;
            EXIT WHEN c_videojuegos%NOTFOUND;

            -- Sumamos uno por cada videojuego encontrado
            v_cantidad_juegos := v_cantidad_juegos + 1;

            DBMS_OUTPUT.PUT_LINE(
                '  Videojuego: ' || v_videojuego ||
                ' | Stock: ' || v_stock
            );
        END LOOP;

        CLOSE c_videojuegos;

        -- Mostramos el total de la categoría
        DBMS_OUTPUT.PUT_LINE(
            'Total de videojuegos distintos: ' || v_cantidad_juegos
        );
    END LOOP;

    CLOSE c_categorias;
END;
/


--Calculo de las unidades vendidas y los ingresos por videojuegos
-- Resumimos las ventas de cada videojuego
SELECT j.id_videojuego,
       j.nombre,
       NVL(SUM(d.cantidad), 0) AS unidades_vendidas,
       NVL(SUM(d.cantidad * d.precio_unitario), 0) AS ingresos
FROM videojuego j
LEFT JOIN detalle_venta d
    ON j.id_videojuego = d.id_videojuego
GROUP BY j.id_videojuego, j.nombre
ORDER BY j.id_videojuego;

--incorporacion de calculos al cursor con paremetros

DECLARE
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    -- Calculamos las ventas de los juegos de una categoría
    CURSOR c_videojuegos (
        p_categoria categoria.id_categoria%TYPE
    ) IS
        SELECT j.nombre,
               NVL(SUM(d.cantidad), 0) AS unidades_vendidas,
               NVL(SUM(d.cantidad * d.precio_unitario), 0) AS ingresos
        FROM videojuego j
        LEFT JOIN detalle_venta d
            ON j.id_videojuego = d.id_videojuego
        WHERE j.id_categoria = p_categoria
        GROUP BY j.id_videojuego, j.nombre
        ORDER BY j.id_videojuego;

    v_id_categoria categoria.id_categoria%TYPE;
    v_categoria categoria.nombre%TYPE;
    v_videojuego videojuego.nombre%TYPE;

    v_unidades NUMBER;
    v_ingresos NUMBER;
    v_cantidad_juegos NUMBER := 0;

BEGIN
    OPEN c_categorias;

    LOOP
        FETCH c_categorias INTO v_id_categoria, v_categoria;
        EXIT WHEN c_categorias%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Categoria: ' || v_categoria);

        v_cantidad_juegos := 0;

        OPEN c_videojuegos(v_id_categoria);

        LOOP
            FETCH c_videojuegos
            INTO v_videojuego, v_unidades, v_ingresos;

            EXIT WHEN c_videojuegos%NOTFOUND;

            v_cantidad_juegos := v_cantidad_juegos + 1;

            DBMS_OUTPUT.PUT_LINE(
                '  Juego: ' || v_videojuego ||
                ' | Unidades vendidas: ' || v_unidades ||
                ' | Ingresos: ' || v_ingresos
            );
        END LOOP;

        CLOSE c_videojuegos;

        DBMS_OUTPUT.PUT_LINE(
            'Total de videojuegos distintos: ' || v_cantidad_juegos
        );
    END LOOP;

    CLOSE c_categorias;
END;
/

--Agregamos los ingresos totales de cada categoría y el total general de la tienda

DECLARE
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    -- Calculamos las ventas de los juegos de una categoría
    CURSOR c_videojuegos (
        p_categoria categoria.id_categoria%TYPE
    ) IS
        SELECT j.nombre,
               NVL(SUM(d.cantidad), 0) AS unidades_vendidas,
               NVL(SUM(d.cantidad * d.precio_unitario), 0) AS ingresos
        FROM videojuego j
        LEFT JOIN detalle_venta d
            ON j.id_videojuego = d.id_videojuego
        WHERE j.id_categoria = p_categoria
        GROUP BY j.id_videojuego, j.nombre
        ORDER BY j.id_videojuego;

    v_id_categoria categoria.id_categoria%TYPE;
    v_categoria categoria.nombre%TYPE;
    v_videojuego videojuego.nombre%TYPE;

    v_unidades NUMBER;
    v_ingresos NUMBER;
    v_cantidad_juegos NUMBER := 0;

    -- Variables nuevas para acumular los ingresos
    v_total_categoria NUMBER := 0;
    v_total_general NUMBER := 0;

BEGIN
    OPEN c_categorias;

    LOOP
        FETCH c_categorias INTO v_id_categoria, v_categoria;
        EXIT WHEN c_categorias%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Categoria: ' || v_categoria);

        -- Cada categoría comienza con sus propios totales en cero
        v_cantidad_juegos := 0;
        v_total_categoria := 0;

        OPEN c_videojuegos(v_id_categoria);

        LOOP
            FETCH c_videojuegos
            INTO v_videojuego, v_unidades, v_ingresos;

            EXIT WHEN c_videojuegos%NOTFOUND;

            v_cantidad_juegos := v_cantidad_juegos + 1;

            -- Sumamos los ingresos del juego a su categoría
            v_total_categoria := v_total_categoria + v_ingresos;

            DBMS_OUTPUT.PUT_LINE(
                '  Juego: ' || v_videojuego ||
                ' | Unidades vendidas: ' || v_unidades ||
                ' | Ingresos: ' || v_ingresos
            );
        END LOOP;

        CLOSE c_videojuegos;

        DBMS_OUTPUT.PUT_LINE(
            'Total de videojuegos distintos: ' || v_cantidad_juegos
        );

        DBMS_OUTPUT.PUT_LINE(
            'Ingresos de la categoria: ' || v_total_categoria
        );

        -- Sumamos los ingresos de la categoría al total general
        v_total_general := v_total_general + v_total_categoria;
    END LOOP;

    CLOSE c_categorias;

    DBMS_OUTPUT.PUT_LINE(
        'Ingresos totales de la tienda: ' || v_total_general
    );
END;
/

-- 4. Funciones y procedimientos almacenados, package y triggers
-- Funcion con parametro para calcular los ingresos de una categoria
CREATE OR REPLACE FUNCTION fn_ingresos_categoria (
    p_id_categoria IN categoria.id_categoria%TYPE
) RETURN NUMBER
IS
    v_categoria categoria.id_categoria%TYPE;
    v_total NUMBER;
BEGIN
    -- Verificamos que la categoria exista
    SELECT id_categoria
    INTO v_categoria
    FROM categoria
    WHERE id_categoria = p_id_categoria;

    -- Sumamos los ingresos de sus videojuegos
    SELECT NVL(SUM(d.cantidad * d.precio_unitario), 0)
    INTO v_total
    FROM videojuego j
    LEFT JOIN detalle_venta d
        ON j.id_videojuego = d.id_videojuego
    WHERE j.id_categoria = p_id_categoria;

    RETURN v_total;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'La categoria indicada no existe.'
        );
END fn_ingresos_categoria;
/


CREATE OR REPLACE FUNCTION fn_ingresos_totales
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(cantidad * precio_unitario), 0)
      INTO v_total
      FROM detalle_venta;

    RETURN v_total;
END fn_ingresos_totales;
/

-- Probamos la funcion con parametro
-- Consultamos los ingresos de cada categoria
SELECT id_categoria,
       nombre,
       fn_ingresos_categoria(id_categoria) AS ingresos
FROM categoria
ORDER BY id_categoria;


--Procedimiento de almacenamiento
-- resumen de ingresos
CREATE OR REPLACE PROCEDURE sp_resumen_ingresos
IS
    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    v_ingresos NUMBER;
    v_total_general NUMBER := 0;
BEGIN
    FOR r_categoria IN c_categorias LOOP

        -- Reutilizamos la funcion para calcular los ingresos
        v_ingresos := fn_ingresos_categoria(
            r_categoria.id_categoria
        );

        DBMS_OUTPUT.PUT_LINE(
            'Categoria: ' || r_categoria.nombre ||
            ' | Ingresos: ' || v_ingresos
        );

        v_total_general := v_total_general + v_ingresos;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(
        'Ingresos totales de la tienda: ' || v_total_general
    );
END sp_resumen_ingresos;
/

-- Ejecutamos el resumen de ingresos

BEGIN
    sp_resumen_ingresos;
END;
/


--PACKAGE
-- INICIO DE ACTUALIZACION DEL REPORTE WEB
-- Especificacion del paquete de reportes
CREATE OR REPLACE PACKAGE pkg_reportes_tienda IS

    FUNCTION ingresos_categoria (
        p_id_categoria IN categoria.id_categoria%TYPE
    ) RETURN NUMBER;

    FUNCTION ingresos_totales RETURN NUMBER;

    PROCEDURE mostrar_resumen;

    -- El inicio se incluye y el fin se excluye.
    PROCEDURE abrir_resumen_periodo (
        p_inicio IN DATE,
        p_fin IN DATE,
        p_filas OUT SYS_REFCURSOR
    );

    PROCEDURE mostrar_resumen_periodo (
        p_inicio IN DATE,
        p_fin IN DATE
    );

END pkg_reportes_tienda;
/


-- Cuerpo del paquete de reportes
CREATE OR REPLACE PACKAGE BODY pkg_reportes_tienda IS

    PROCEDURE validar_periodo (
        p_inicio IN DATE,
        p_fin IN DATE
    ) IS
        e_periodo_invalido EXCEPTION;
    BEGIN
        IF p_inicio IS NULL OR p_fin IS NULL OR p_inicio >= p_fin THEN
            RAISE e_periodo_invalido;
        END IF;
    EXCEPTION
        WHEN e_periodo_invalido THEN
            RAISE_APPLICATION_ERROR(
                -20042, 'El inicio y el fin son obligatorios. El fin debe ser posterior al inicio.'
            );
    END validar_periodo;

    FUNCTION ingresos_categoria (
        p_id_categoria IN categoria.id_categoria%TYPE
    ) RETURN NUMBER
    IS
    BEGIN
        RETURN fn_ingresos_categoria(p_id_categoria);
    END ingresos_categoria;

    FUNCTION ingresos_totales RETURN NUMBER
    IS
    BEGIN
        RETURN fn_ingresos_totales;
    END ingresos_totales;

    PROCEDURE mostrar_resumen
    IS
    BEGIN
        sp_resumen_ingresos;
    END mostrar_resumen;

    PROCEDURE abrir_resumen_periodo (
        p_inicio IN DATE,
        p_fin IN DATE,
        p_filas OUT SYS_REFCURSOR
    ) IS
    BEGIN
        validar_periodo(p_inicio, p_fin);

        OPEN p_filas FOR
            SELECT c.nombre AS categoria,
                   NVL(SUM(vp.importe), 0) AS ingresos
              FROM categoria c
              LEFT JOIN videojuego j
                 ON j.id_categoria = c.id_categoria
              LEFT JOIN (
                  SELECT d.id_videojuego,
                         SUM(d.cantidad * d.precio_unitario) AS importe
                    FROM detalle_venta d
                    JOIN venta v ON v.id_venta = d.id_venta
                   WHERE v.fecha >= p_inicio AND v.fecha < p_fin
                   GROUP BY d.id_videojuego
              ) vp ON vp.id_videojuego = j.id_videojuego
             GROUP BY c.id_categoria, c.nombre
             ORDER BY c.id_categoria;
    END abrir_resumen_periodo;

    PROCEDURE mostrar_resumen_periodo (
        p_inicio IN DATE,
        p_fin IN DATE
    ) IS
        v_filas SYS_REFCURSOR;
        v_categoria categoria.nombre%TYPE;
        v_ingresos NUMBER;
        v_total NUMBER := 0;
    BEGIN
        abrir_resumen_periodo(p_inicio, p_fin, v_filas);

        LOOP
            FETCH v_filas INTO v_categoria, v_ingresos;
            EXIT WHEN v_filas%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE('Categoria: ' || v_categoria || ' | Ingresos: ' || v_ingresos);
            v_total := v_total + v_ingresos;
        END LOOP;

        CLOSE v_filas;
        DBMS_OUTPUT.PUT_LINE('Ingresos del periodo: ' || v_total);
    EXCEPTION
        WHEN OTHERS THEN
            IF v_filas%ISOPEN THEN
                CLOSE v_filas;
            END IF;
            RAISE;
    END mostrar_resumen_periodo;

END pkg_reportes_tienda;
/

-- FIN DE ACTUALIZACION DEL REPORTE WEB

-- Procedimiento con parametros para invocar el reporte desde otros bloques.
CREATE OR REPLACE PROCEDURE sp_resumen_ingresos_periodo (
    p_inicio IN DATE,
    p_fin IN DATE
)
IS
BEGIN
    pkg_reportes_tienda.mostrar_resumen_periodo(p_inicio, p_fin);
END sp_resumen_ingresos_periodo;
/

-- Probamos la funcion del paquete
SELECT id_categoria,
       nombre,
       pkg_reportes_tienda.ingresos_categoria(id_categoria) AS ingresos
FROM categoria
ORDER BY id_categoria;

-- Probamos el procedimiento del paquete

BEGIN
    pkg_reportes_tienda.mostrar_resumen;
END;
/

--TRIGGER

-- Registramos automaticamente los cambios de stock
CREATE OR REPLACE TRIGGER trg_auditoria_stock
AFTER UPDATE OF stock ON videojuego
FOR EACH ROW
BEGIN
    -- Guardamos el historial solo si el valor cambio
    IF :OLD.stock <> :NEW.stock THEN
        INSERT INTO auditoria_stock (
            id_videojuego,
            stock_anterior,
            stock_nuevo,
            fecha_cambio,
            usuario
        )
        VALUES (
            :NEW.id_videojuego,
            :OLD.stock,
            :NEW.stock,
            SYSTIMESTAMP,
            SYS_CONTEXT('USERENV', 'SESSION_USER')
        );
    END IF;
END trg_auditoria_stock;
/

-- Una entrada por sentencia que actualiza el stock, aunque afecte varias filas.
CREATE OR REPLACE TRIGGER trg_auditoria_stock_sentencia
AFTER UPDATE OF stock ON videojuego
BEGIN
    INSERT INTO auditoria_stock_sentencia (usuario)
    VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'));
END trg_auditoria_stock_sentencia;
/

-- 5. Pruebas del reporte y de la auditoria
-- Marcamos el inicio de la prueba
SAVEPOINT prueba_auditoria;

-- Aumentamos en una unidad el stock de Isla Perdida
UPDATE videojuego
SET stock = stock + 1
WHERE id_videojuego = 1;


-- Comprobamos el registro generado por el trigger
SELECT id_auditoria,
       id_videojuego,
       stock_anterior,
       stock_nuevo,
       fecha_cambio,
       usuario
FROM auditoria_stock
WHERE id_videojuego = 1
ORDER BY id_auditoria DESC;


-- Deshacemos los cambios de esta prueba
ROLLBACK TO prueba_auditoria;


--consulta el stock anterior y el nuevo con una unidad mas
SELECT id_auditoria,
       id_videojuego,
       stock_anterior,
       stock_nuevo,
       fecha_cambio,
       usuario
FROM auditoria_stock
WHERE id_videojuego = 1
ORDER BY id_auditoria DESC;

-- comprobacion de valor anterior luego se usar ROLLBACK TO
SELECT id_videojuego, nombre, stock
FROM videojuego
WHERE id_videojuego = 1;

-- Pruebas de la transversal.
-- En una instalacion nueva, los datos de ejemplo de septiembre suman 185000 CLP.
BEGIN
    sp_resumen_ingresos_periodo(DATE '2026-09-01', DATE '2026-10-01');
END;
/

SELECT pkg_reportes_tienda.ingresos_totales() AS ingresos_totales
FROM dual;

DECLARE
    v_auditorias_fila NUMBER;
    v_auditorias_sentencia NUMBER;
    v_antes_fila NUMBER;
    v_antes_sentencia NUMBER;
    v_filas_actualizadas PLS_INTEGER;
    v_total_esperado NUMBER;
BEGIN
    SAVEPOINT prueba_transversal;

    SELECT NVL(SUM(cantidad * precio_unitario), 0)
      INTO v_total_esperado
      FROM detalle_venta;

    IF pkg_reportes_tienda.ingresos_totales() <> v_total_esperado THEN
        RAISE_APPLICATION_ERROR(-20991, 'El total del package no coincide con el detalle.');
    END IF;

    BEGIN
        pkg_reportes_tienda.mostrar_resumen_periodo(DATE '2026-10-01', DATE '2026-09-01');
        RAISE_APPLICATION_ERROR(-20992, 'El reporte acepto un periodo invertido.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20042 THEN
                RAISE;
            END IF;
    END;

    SELECT COUNT(*) INTO v_antes_fila FROM auditoria_stock;
    SELECT COUNT(*) INTO v_antes_sentencia FROM auditoria_stock_sentencia;

    UPDATE videojuego
       SET stock = stock + 1
     WHERE id_videojuego IN (
        SELECT id_videojuego
          FROM (SELECT id_videojuego FROM videojuego ORDER BY id_videojuego)
         WHERE ROWNUM <= 2
     );
    v_filas_actualizadas := SQL%ROWCOUNT;

    SELECT COUNT(*) INTO v_auditorias_fila FROM auditoria_stock;
    SELECT COUNT(*) INTO v_auditorias_sentencia FROM auditoria_stock_sentencia;

    IF v_auditorias_fila - v_antes_fila <> v_filas_actualizadas
        OR v_auditorias_sentencia - v_antes_sentencia <> 1 THEN
        RAISE_APPLICATION_ERROR(-20993, 'Los registros de auditoria no coinciden con la actualizacion.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Auditorias de fila: ' || v_filas_actualizadas || ' | Auditorias de sentencia: 1'
    );

    ROLLBACK TO prueba_transversal;
    DBMS_OUTPUT.PUT_LINE('Pruebas correctas: total, periodo invalido y auditoria de stock.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO prueba_transversal;
        RAISE;
END;
/

-- Diagnostico de compilacion. Esta consulta debe devolver cero filas.
SELECT name, type, line, position, text
  FROM user_errors
 WHERE name IN (
     'FN_INGRESOS_CATEGORIA',
     'FN_INGRESOS_TOTALES',
     'SP_RESUMEN_INGRESOS',
     'SP_RESUMEN_INGRESOS_PERIODO',
     'PKG_REPORTES_TIENDA',
     'TRG_AUDITORIA_STOCK',
     'TRG_AUDITORIA_STOCK_SENTENCIA'
 )
   AND attribute = 'ERROR'
 ORDER BY name, type, sequence;
 
 
 
 