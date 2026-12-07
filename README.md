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

## 6. Validar el funcionamiento del proyecto

Las pruebas se realizan con el esquema Oracle y la base MongoDB de demostración configurados en los pasos 2 y 3. En SQL Developer, habilite la salida con `SET SERVEROUTPUT ON`. Para ejecutar un bloque del [script SQL](sql/LENZGAMES_TRANSVERSAL.sql), seleccione desde `DECLARE` o `BEGIN` hasta la línea con `/` y pulse **F5**.

| Componente | Procedimiento | Resultado esperado |
| --- | --- | --- |
| `RECORD` y `VARRAY` · IE1.1.1 | Ejecute el bloque **Ahora uniremos RECORD y VARRAY**. Repita la prueba en la hoja de consulta con el ID `1` en lugar del `2`. | Mundo Lunar (ID `2`) aparece sin alertas e Isla Perdida (ID `1`) genera una alerta de stock bajo. El `RECORD` agrupa nombre, stock y mínimo, y el `VARRAY` admite hasta dos alertas. |
| Cursores y bucles anidados · IE1.2.1 | Ejecute el bloque **Agregamos los ingresos totales de cada categoría y el total general de la tienda**. | `c_categorias` recorre las categorías sin parámetros y `c_videojuegos` recibe el ID de cada categoría. Con los datos iniciales, el resultado es **$140.000** para Aventura, **$45.000** para Deportes y **$185.000 CLP** en total. |
| Excepciones · IE1.3.1 | Ejecute el bloque **Consultamos un videojuego y guardamos sus datos en un RECORD** con `v_id_videojuego := 99` y repítalo con `0`. | El ID `99` activa `NO_DATA_FOUND` y se informa que el videojuego no existe. El ID `0` activa la excepción de negocio `e_id_invalido`. |
| Funciones, procedimientos y package · IE2.1.1, IE2.1.2, IE2.2.1 e IE2.4.1 | Ejecute las consultas Oracle indicadas más abajo y consulte el mismo período en **Ingresos Oracle** del panel. | La función devuelve un monto y el procedimiento muestra el desglose. El panel obtiene los datos mediante `pkg_reportes_tienda.abrir_resumen_periodo`, llamado desde [reportes-oracle.js](LenzGames/reportes-oracle.js). |
| Triggers · IE2.3.1 | En **Pruebas de la transversal**, ejecute el bloque `DECLARE` que empieza declarando `v_auditorias_fila`. | Se generan **2 auditorías de fila y 1 de sentencia**. Un trigger registra cada videojuego modificado y el otro registra una vez la instrucción `UPDATE`. El bloque revierte el cambio de stock al finalizar. |
| Modelo documental · IE3.2.1 | Consulte `videojuegos`, `carritos` y `pedidos` en Compass. Para generar un pedido de ejemplo, siga el paso 4. | Cada documento de videojuego agrupa su información y el `historial_precio`. Los carritos y los pedidos se almacenan en sus propias colecciones. |
| CRUD en MongoDB · IE3.3.1 | Siga el paso 4 con el juego temporal `Prueba Transversal`. | El documento aparece en Compass al crearlo. Al cambiar el precio de **$10.000 a $12.000**, el historial conserva el valor anterior. Tras eliminarlo, el filtro deja de devolver el documento. |

MongoDB permite consultar los detalles y el historial de cada videojuego en un mismo documento. Oracle relaciona las ventas con sus categorías y conserva la auditoría de stock. Una mejora futura es vincular los pedidos web con las ventas de Oracle para consolidar los ingresos. Esta distribución responde a las necesidades del catálogo y del reporte de ventas (IE1.4.1 e IE3.1.1).

### Consultas de verificación en Oracle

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

La validación del rango de fechas se comprueba por separado con el siguiente bloque. Se espera el error `ORA-20042` porque la fecha de término es anterior a la fecha de inicio.

```sql
BEGIN
    pkg_reportes_tienda.mostrar_resumen_periodo(
        DATE '2026-10-01',
        DATE '2026-09-01'
    );
END;
/
```

La prueba de integración del paso 5 permite comprobar que el panel refleja el cambio en Oracle. El total pasa de **$185.000 a $187.000 CLP** al actualizar el precio de ejemplo y vuelve a su valor inicial al restaurarlo.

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
