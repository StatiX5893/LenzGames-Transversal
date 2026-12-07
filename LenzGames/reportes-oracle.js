const oracledb = require('oracledb');

function esFechaIso(valor) {
  if (typeof valor !== 'string' || !/^(?!0000)\d{4}-\d{2}-\d{2}$/.test(valor)) return false;
  const fecha = new Date(valor + 'T00:00:00Z');
  return Number.isFinite(fecha.getTime()) && fecha.toISOString().slice(0, 10) === valor;
}

async function reporteOracle(req, res) {
  const { inicio, fin } = req.query;
  if (!esFechaIso(inicio) || !esFechaIso(fin) || inicio >= fin) {
    return res.status(400).json({ error: 'Ingresa fechas válidas. La fecha de fin debe ser posterior al inicio.' });
  }

  const user = process.env.ORACLE_USER;
  const password = process.env.ORACLE_PASSWORD;
  const connectString = process.env.ORACLE_CONNECT_STRING;
  if (!user || !password || !connectString) {
    return res.status(503).json({ error: 'Falta configurar la conexión a Oracle en el archivo .env.' });
  }

  let conexion;
  let cursor;
  try {
    conexion = await oracledb.getConnection({ user, password, connectString });
    const resultado = await conexion.execute(
      `BEGIN
         pkg_reportes_tienda.abrir_resumen_periodo(
           TO_DATE(:inicio, 'FXYYYY-MM-DD'),
           TO_DATE(:fin, 'FXYYYY-MM-DD'),
           :filas
         );
       END;`,
      { inicio, fin, filas: { dir: oracledb.BIND_OUT, type: oracledb.CURSOR } },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    );
    cursor = resultado.outBinds.filas;
    const categorias = (await cursor.getRows()).map(({ CATEGORIA, INGRESOS }) => ({
      nombre: CATEGORIA,
      ingresos: INGRESOS
    }));
    const total = categorias.reduce((suma, { ingresos }) => suma + ingresos, 0);
    return res.json({ inicio, fin, categorias, total });
  } catch (err) {
    console.error('Reporte Oracle:', err.code || err.name);
    return res.status(503).json({ error: 'No se pudo consultar Oracle. Revisa la conexión y que el package actualizado esté compilado.' });
  } finally {
    try {
      if (cursor) await cursor.close();
    } catch (err) {
      console.error('Cerrar cursor Oracle:', err.code || err.name);
    } finally {
      try {
        if (conexion) await conexion.close();
      } catch (err) {
        console.error('Cerrar conexión Oracle:', err.code || err.name);
      }
    }
  }
}

module.exports = reporteOracle;
