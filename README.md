# LENZ Games · Evaluación Final Transversal

Tienda de videojuegos. MongoDB guarda el catálogo, los carritos y los pedidos de la tienda. Oracle guarda las ventas del modelo relacional y ejecuta el reporte de ingresos y la auditoría de stock. El panel de administración consulta ambos motores a través de Node.js y Express. Cada motor trabaja con sus propios datos de ejemplo.

## Archivos de la entrega

| Ruta | Contenido |
| --- | --- |
| [docs/LENZ_Games_Informe_Transversal.docx](docs/LENZ_Games_Informe_Transversal.docx) | Informe final con el anexo transversal y las evidencias originales. |
| [docs/LENZ_Games_Presentacion_Transversal.pptx](docs/LENZ_Games_Presentacion_Transversal.pptx) | Presentación final con notas para la exposición. |
| [sql/LENZGAMES_TRANSVERSAL.sql](sql/LENZGAMES_TRANSVERSAL.sql) | Instalación de Oracle, datos de ejemplo, código PL/SQL y pruebas. |
| [LenzGames/](LenzGames/) | Aplicación web, modelos de MongoDB, datos iniciales y conexión a Oracle. |

## 1. Preparar el entorno

Instala Git, VS Code, Node.js 24 LTS, MongoDB Community Server, MongoDB Compass, Oracle Database y Oracle SQL Developer. Si los servidores de base de datos ya están instalados, ten a mano la conexión de MongoDB y el host, puerto y nombre de servicio de Oracle. Compass y SQL Developer se usan para consultar sus respectivos servidores.

Abre en VS Code la carpeta que contiene este README. En Windows, los comandos siguientes se ejecutan en la terminal PowerShell. Si descargaste el proyecto como ZIP, extráelo antes de abrir la carpeta.

## 2. Instalar el esquema de Oracle

1. En SQL Developer, conecta con un **esquema de trabajo vacío** con permisos para crear tablas y objetos PL/SQL. Puedes usar `TIENDA_VIDEOJUEGOS` si ese usuario existe en tu instalación y el esquema está vacío.
2. Abre [LENZGAMES_TRANSVERSAL.sql](sql/LENZGAMES_TRANSVERSAL.sql), elige esa conexión y ejecuta todo con **F5**. El script crea las tablas, carga datos de septiembre de 2026, compila los objetos y ejecuta las pruebas.
3. Al final de la salida, busca `Auditorias de fila: 2 | Auditorias de sentencia: 1` y el mensaje de pruebas correctas.

Si ya tienes el esquema anterior de LENZ Games completo, puedes actualizar únicamente el reporte. Selecciona desde `INICIO DE ACTUALIZACION DEL REPORTE WEB` hasta `FIN DE ACTUALIZACION DEL REPORTE WEB`, incluida la barra `/` que cierra el cuerpo del package, y ejecuta esa selección con F5. Comprueba que la especificación y el cuerpo compilen.

## 3. Conectar la aplicación desde VS Code

Verifica que el servidor de MongoDB esté en ejecución. En Compass, abre una conexión local con `mongodb://127.0.0.1:27017`. Si el proyecto ya funciona con esa conexión, puedes reutilizarla.

Desde la raíz del repositorio, ejecuta:

```powershell
cd .\LenzGames
npm.cmd ci
if (-not (Test-Path -LiteralPath .env)) { Copy-Item -LiteralPath .env.example -Destination .env }
```

Abre el archivo `LenzGames/.env` en VS Code. Guarda la configuración con los valores de tu equipo.

| Variable | Valor |
| --- | --- |
| `PORT` | `3000` o un puerto libre. |
| `MONGO_URI` | `mongodb://127.0.0.1:27017/lenz_games` para MongoDB local. Puedes usar `lenz_games_demo` como nombre de una base de demostración independiente. |
| `ADMIN_PASSWORD` | Contraseña que eliges para entrar al panel. |
| `ORACLE_USER` | Usuario del esquema donde ejecutaste el SQL. |
| `ORACLE_PASSWORD` | Contraseña de ese usuario de Oracle. |
| `ORACLE_CONNECT_STRING` | `host:puerto/servicio` con los datos de la conexión de SQL Developer. Un ejemplo es `localhost:1521/XEPDB1`. |

La aplicación toma la conexión de MongoDB de `MONGO_URI`. Para ver sus documentos en Compass, abre el mismo servidor y la base que indica esa variable. Oracle usa las tres variables `ORACLE_…` para consultar el esquema desde el panel.

Para cargar un catálogo de ejemplo en una **base MongoDB de demostración**, ejecuta una vez:

```powershell
npm.cmd run seed
```

El script carga cinco videojuegos y reemplaza los documentos de `videojuegos` y `carritos` en la base configurada. Si esa base contiene datos que quieres conservar, omite el comando o usa una base de demostración nueva. Refresca Compass después de la carga.

Inicia la aplicación:

```powershell
npm.cmd start
```

La terminal debe mostrar `Conectado a MongoDB`. Abre la [tienda](http://localhost:3000) o entra al [panel de administración](http://localhost:3000/panel) con `ADMIN_PASSWORD`. Si cambiaste el puerto, ajusta la dirección. Si editas `.env` mientras la aplicación está abierta, detén el proceso con **Ctrl+C** y vuelve a ejecutar `npm.cmd start`.

## 4. Pruebas y consultas de MongoDB

1. En el panel, abre **Videojuegos**. Crea **Prueba Transversal**, con categoría **Aventura**, plataforma **PC**, precio **$10.000** y stock **5**.
2. En Compass, elige la base de `MONGO_URI`, entra a **videojuegos** y usa el filtro `{ "nombre": "Prueba Transversal" }`.
3. Edita el precio a **$12.000** desde el panel. Refresca Compass y revisa que `precio` sea `12000` y que `historial_precio` registre el precio anterior de `10000`.
4. Elimina el videojuego de prueba desde el panel. Repite el filtro en Compass y comprueba que el documento desapareció.
5. Desde la tienda, usa un juego de ejemplo para probar el carrito. Para demostrar el flujo de pedidos, completa un pedido con datos ficticios y revisa que aparezca en **Pedidos** del panel y en **pedidos** de Compass.

Puedes usar estos filtros en la pestaña **Documents** de Compass:

| Colección | Filtro | Resultado |
| --- | --- | --- |
| `videojuegos` | `{ "categoria": "Aventura" }` | Catálogo de aventura. |
| `videojuegos` | `{ "plataformas": "PC", "stock": { "$gt": 0 } }` | Juegos de PC con stock disponible. |
| `pedidos` | `{ "estado": "Pagado" }` | Pedidos marcados como pagados. |

Para agrupar juegos por categoría, usa el shell de Compass con la base de demostración seleccionada:

```javascript
db.videojuegos.aggregate([
  { $group: { _id: "$categoria", juegos: { $sum: 1 } } },
  { $sort: { juegos: -1, _id: 1 } }
])
```

Como comprobación de la API pública, abre [GET /api/videojuegos](http://localhost:3000/api/videojuegos) en el navegador. Debe devolver el catálogo en JSON.

## 5. Pruebas y consultas de Oracle

En SQL Developer, ejecuta lo siguiente con **F5** en la conexión de LENZ Games:

```sql
SET SERVEROUTPUT ON

SELECT USER AS esquema_actual,
       SYS_CONTEXT('USERENV', 'SERVICE_NAME') AS servicio_actual
FROM dual;

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'PKG_REPORTES_TIENDA',
    'SP_RESUMEN_INGRESOS_PERIODO',
    'TRG_AUDITORIA_STOCK',
    'TRG_AUDITORIA_STOCK_SENTENCIA'
)
ORDER BY object_name, object_type;

BEGIN
    sp_resumen_ingresos_periodo(DATE '2026-09-01', DATE '2026-10-01');
END;
/
```

Los objetos deben aparecer como `VALID`. En el panel, abre **Ingresos Oracle**, ingresa desde **01/09/2026** hasta **01/10/2026** y presiona **Consultar Oracle**. El día de inicio se incluye y el de fin se excluye.

| Categoría | Total con los datos iniciales |
| --- | ---: |
| Aventura | $140.000 |
| Deportes | $45.000 |
| **Total** | **$185.000 CLP** |

### Demostrar que el panel consulta Oracle en vivo

Haz la prueba en el esquema de demostración recién instalado. Primero confirma que la fila de ejemplo tiene cantidad `2` y precio unitario `30000`:

```sql
SELECT id_venta, id_videojuego, cantidad, precio_unitario
FROM detalle_venta
WHERE id_venta = 1 AND id_videojuego = 1;
```

Después, ejecuta este bloque por separado:

```sql
UPDATE detalle_venta
SET precio_unitario = 31000
WHERE id_venta = 1 AND id_videojuego = 1
  AND cantidad = 2 AND precio_unitario = 30000;

COMMIT;
```

Tras comprobar que se actualizó una fila, vuelve a pulsar **Consultar Oracle** con las mismas fechas. El total sube a **$187.000 CLP**. El `COMMIT` hace visible el cambio para la conexión de la aplicación. Al terminar, restaura el precio de ejemplo:

```sql
UPDATE detalle_venta
SET precio_unitario = 30000
WHERE id_venta = 1 AND id_videojuego = 1
  AND cantidad = 2 AND precio_unitario = 31000;

COMMIT;
```

Consulta nuevamente para confirmar que el total vuelve a **$185.000 CLP**. Para probar la validación del período, usa la misma fecha en ambos campos. El panel debe mostrar un mensaje de error. Para demostrar los triggers, utiliza las pruebas de auditoría del SQL, que revierten el cambio de stock al finalizar.

## 6. Guía de pruebas para la defensa según la rúbrica

Antes de exponer, deja abierta la tienda, el panel, MongoDB Compass y SQL Developer. Usa el esquema Oracle y la base MongoDB de demostración de los pasos 2 y 3. En SQL Developer habilita la salida con `SET SERVEROUTPUT ON`. Para repetir un bloque del archivo SQL, selecciónalo desde `DECLARE` o `BEGIN` hasta la línea con `/` y presiona **F5**.

| Si te piden demostrar… | Qué debes ejecutar o abrir | Qué debes mostrar y explicar |
| --- | --- | --- |
| **IE1.1.1 · RECORD y VARRAY** | En el SQL, busca **Ahora uniremos RECORD y VARRAY**. Prueba primero con el ID `2` y luego cambia a `1` solo en la hoja de consulta. | Con el ID `2` se muestra **Mundo Lunar** sin alertas. Con el ID `1` se muestra **Isla Perdida** con alerta de stock bajo. El `RECORD` reúne nombre, stock y mínimo. El `VARRAY` guarda hasta dos alertas. |
| **IE1.2.1 · Cursores y bucles anidados** | Busca **Agregamos los ingresos totales de cada categoría y el total general de la tienda** y ejecuta ese bloque. | `c_categorias` recorre las categorías sin parámetros. `c_videojuegos` recibe el ID de cada categoría y obtiene sus juegos y ventas. La salida agrupa los juegos y suma **$140.000** para Aventura, **$45.000** para Deportes y **$185.000** en total, con los datos iniciales. |
| **IE1.3.1 · Excepciones** | Busca **Consultamos un videojuego y guardamos sus datos en un RECORD**. Ejecuta el bloque con `v_id_videojuego := 99` y luego con `0`. Ejecuta también la prueba de período inválido de abajo. | Con `99`, Oracle genera la excepción predefinida `NO_DATA_FOUND` y el bloque muestra que el juego no existe. Con `0`, el código lanza su propia excepción `e_id_invalido`. El package rechaza el período invertido con `ORA-20042`. |
| **IE2.1.1, IE2.1.2 e IE2.2.1 · Procedimientos, funciones y package** | Ejecuta las consultas de abajo y luego repite el reporte desde **Ingresos Oracle** del panel. | La función devuelve un monto, el procedimiento imprime el resumen y el package permite reutilizar el reporte. Muestra cómo el endpoint llama a `pkg_reportes_tienda.abrir_resumen_periodo` desde [reportes-oracle.js](LenzGames/reportes-oracle.js). |
| **IE2.3.1 · Triggers** | En el SQL, busca **Pruebas de la transversal** y ejecuta el bloque `DECLARE` que empieza declarando `v_auditorias_fila`. | En el esquema de ejemplo se esperan **2 auditorías de fila y 1 de sentencia**. El primer trigger registra cada videojuego modificado. El segundo registra un solo evento por `UPDATE`. El bloque revierte los cambios al finalizar. |
| **IE3.2.1 · Modelo NoSQL** | Abre **videojuegos**, **carritos** y **pedidos** en Compass. Usa el pedido ficticio del paso 4 para ver documentos en las colecciones de la tienda. | Muestra un videojuego con `historial_precio`. Explica por qué un documento puede agrupar los campos del juego y sus cambios de precio, y en qué casos conviene el modelo relacional de Oracle. |
| **IE3.3.1 · CRUD** | Sigue el **paso 4** con el juego `Prueba Transversal`. | Crea a **$10.000**, lee en Compass, actualiza a **$12.000** y muestra **$10.000** en el historial. Elimina el juego de prueba y repite el filtro para comprobar que desapareció. |
| **Defensa · IE1.4.1, IE2.4.1 e IE3.1.1** | Explica primero el problema de negocio. Después muestra el CRUD, ejecuta una prueba PL/SQL y abre el reporte de Oracle en el panel. | Une cada prueba con su propósito: administrar el catálogo, generar ingresos por categoría y auditar el stock. Compara documentos con tablas relacionadas, explica la reutilización del package y plantea como mejora vincular los pedidos web con las ventas de Oracle. |

### Consultas rápidas para mostrar en Oracle

Con los datos iniciales, las dos primeras consultas devuelven **$140.000** y **$185.000 CLP**. El procedimiento muestra el desglose de septiembre por categoría.

```sql
SET SERVEROUTPUT ON

SELECT fn_ingresos_categoria(1) AS ingresos_aventura FROM dual;
SELECT pkg_reportes_tienda.ingresos_totales() AS total_tienda FROM dual;

BEGIN
    sp_resumen_ingresos_periodo(DATE '2026-09-01', DATE '2026-10-01');
END;
/
```

Ejecuta el siguiente bloque por separado si te piden provocar el error de negocio. La salida esperada es `ORA-20042`.

```sql
BEGIN
    pkg_reportes_tienda.mostrar_resumen_periodo(
        DATE '2026-10-01',
        DATE '2026-09-01'
    );
END;
/
```

Si te piden comprobar la conexión en vivo, sigue la prueba del paso 5. Muestra el cambio de **$185.000 a $187.000 CLP**, restaura el precio y confirma el total inicial.

## Si algo falla

| Síntoma | Qué revisar |
| --- | --- |
| `npm ci` no encuentra `package.json`. | En la terminal entra a `LenzGames`. |
| La tienda abre y el catálogo está vacío. | Revisa la conexión a MongoDB y el nombre de base en `MONGO_URI`. Si es una base nueva, ejecuta el seed allí. |
| El panel vuelve a pedir acceso. | Usa `ADMIN_PASSWORD`. Si reiniciaste el servidor, inicia sesión de nuevo. |
| El panel recibe un error al consultar Oracle. | Revisa las variables `ORACLE_…`, confirma el servicio desde SQL Developer y verifica que el package y su cuerpo estén en estado `VALID`. |
| Oracle indica que el nombre de la tabla ya existe. | Usa un esquema vacío para la instalación completa. Si ya tienes el esquema del proyecto, aplica la actualización del reporte descrita en el paso 2. |
| El puerto de la aplicación está ocupado. | Cierra la instancia anterior o configura otro `PORT`, por ejemplo `3001`. |

## Archivos que se comparten por Git

La entrega incluye el código, las portadas, el SQL, los documentos, `.env.example` y `package-lock.json`. El `.env` local se crea en cada PC y `node_modules` se genera con `npm ci`. Git ignora ambos.
