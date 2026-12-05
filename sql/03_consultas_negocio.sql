--1
SELECT
    id_cuenta_bancaria_empresa,
    alias_cuenta,
    banco,
    numero_cuenta,
    tipo_cuenta,
    moneda,
    saldo_actual
FROM tesoreria.cuenta_bancaria_empresa
ORDER BY moneda ASC, saldo_actual DESC, id_cuenta_bancaria_empresa ASC;
--2
SELECT
    fecha_movimiento,
    numero_comprobante,
    tipo_movimiento,
    monto,
    estado,
    glosa,
    id_movimiento
FROM tesoreria.movimiento_tesoreria
WHERE estado = 'EJECUTADO'
ORDER BY fecha_movimiento DESC, monto DESC, id_movimiento ASC;
--3
SELECT
    fecha_venta,
    numero_factura,
    estado,
    metodo_pago,
    total_venta,
    id_venta
FROM tesoreria.venta
ORDER BY fecha_venta DESC, total_venta DESC, id_venta ASC;
--4
SELECT
    p.razon_social,
    p.nit,
    p.correo_electronico,
    tp.numero_telefono_proveedor,
    cbp.banco,
    cbp.numero_cuenta,
    cbp.tipo_cuenta,
    cbp.es_activa,
    p.id_proveedor
FROM tesoreria.proveedor p
INNER JOIN tesoreria.cuenta_bancaria_proveedor cbp
    ON p.id_cuenta_bancaria_proveedor = cbp.id_cuenta_bancaria_proveedor
LEFT JOIN tesoreria.telefono_proveedor tp
    ON p.id_proveedor = tp.id_proveedor
ORDER BY p.razon_social ASC, p.id_proveedor ASC, tp.id_telefono_proveedor ASC;
--5
SELECT
    ps.anio,
    ps.mes,
    ps.estado AS estado_planilla,
    e.apellido_paterno || ' ' || e.primer_nombre AS empleado,
    e.ci,
    dn.salario_base_mes,
    dn.bonos,
    dn.otros_descuentos,
    (dn.salario_base_mes + dn.bonos - dn.otros_descuentos) AS neto_pagar
FROM tesoreria.detalle_nomina dn
INNER JOIN tesoreria.planilla_sueldos ps
    ON dn.id_planilla = ps.id_planilla
INNER JOIN tesoreria.empleado e
    ON dn.id_empleado = e.id_empleado
ORDER BY ps.anio DESC, ps.mes DESC, neto_pagar DESC, e.apellido_paterno ASC;
--6
SELECT
    e.estado,
    e.apellido_paterno || ' ' || e.primer_nombre AS empleado,
    e.ci,
    e.correo_electronico,
    e.id_empleado
FROM tesoreria.empleado e
LEFT JOIN tesoreria.cuenta_bancaria_empleado cbe
    ON e.id_empleado = cbe.id_empleado
WHERE cbe.id_cuenta_bancaria_empleado IS NULL
ORDER BY e.estado ASC, e.apellido_paterno ASC, e.id_empleado ASC;
--7
SELECT
    o.fecha_operacion,
    o.tipo_operacion,
    o.referencia,
    o.estado AS estado_operacion,
    mt.numero_comprobante,
    ac.numero_asiento,
    ac.estado AS estado_asiento,
    mc.tipo_movimiento AS tipo_contable,
    mc.cuenta_contable,
    mc.monto AS monto_contable,
    o.id_operacion
FROM tesoreria.operacion o
LEFT JOIN tesoreria.movimiento_tesoreria mt
    ON o.id_movimiento = mt.id_movimiento
INNER JOIN tesoreria.movimientos_contables mc
    ON o.id_operacion = mc.id_operacion
INNER JOIN tesoreria.asiento_contable ac
    ON mc.id_asiento_contable = ac.id_asiento_contable
ORDER BY o.fecha_operacion DESC, o.id_operacion ASC, mc.tipo_movimiento DESC, mc.id_movimiento_contable ASC;
--8
SELECT
    tipo_movimiento,
    cantidad_movimientos,
    total_monto
FROM (
    SELECT
        tipo_movimiento,
        COUNT(*) AS cantidad_movimientos,
        SUM(monto) AS total_monto
    FROM tesoreria.movimiento_tesoreria
    WHERE estado = 'EJECUTADO'
    GROUP BY tipo_movimiento
) sub
ORDER BY total_monto DESC, tipo_movimiento ASC;
--9
SELECT
    metodo_pago,
    cantidad_ventas,
    total_recaudado
FROM (
    SELECT
        metodo_pago,
        COUNT(*) AS cantidad_ventas,
        SUM(total_venta) AS total_recaudado
    FROM tesoreria.venta
    WHERE estado = 'COMPLETADA'
    GROUP BY metodo_pago
) sub
ORDER BY total_recaudado DESC, metodo_pago ASC;
--10
SELECT
    cuenta_contable,
    tipo_movimiento,
    cantidad_apuntes,
    monto_acumulado
FROM (
    SELECT
        cuenta_contable,
        tipo_movimiento,
        COUNT(*) AS cantidad_apuntes,
        SUM(monto) AS monto_acumulado
    FROM tesoreria.movimientos_contables
    GROUP BY cuenta_contable, tipo_movimiento
    HAVING SUM(monto) > 5000.00
) sub
ORDER BY monto_acumulado DESC, cuenta_contable ASC, tipo_movimiento ASC;
--11
SELECT
    salario_base_mes,
    apellido_paterno || ' ' || primer_nombre AS empleado,
    ci,
    id_empleado
FROM (
    SELECT DISTINCT
        e.id_empleado,
        e.ci,
        e.primer_nombre,
        e.apellido_paterno,
        dn.salario_base_mes
    FROM tesoreria.empleado e
    INNER JOIN tesoreria.detalle_nomina dn
        ON e.id_empleado = dn.id_empleado
    WHERE dn.salario_base_mes > (
        SELECT AVG(salario_base_mes)
        FROM tesoreria.detalle_nomina
    )
) sub
ORDER BY salario_base_mes DESC, apellido_paterno ASC, id_empleado ASC;
--12
SELECT
    fecha_operacion,
    clasificacion_tesoreria,
    referencia,
    estado,
    id_operacion
FROM (
    SELECT
        o.id_operacion,
        o.fecha_operacion,
        o.referencia,
        CASE o.tipo_operacion
            WHEN 'PAGO_NOMINA' THEN 'Egreso - Nómina de personal'
            WHEN 'PAGO_PROVEEDOR' THEN 'Egreso - Proveedores'
            WHEN 'INGRESO_VENTAS' THEN 'Ingreso - Recaudación de ventas'
            WHEN 'OTRO_EGRESO' THEN 'Egreso - Otros gastos operativos'
        END AS clasificacion_tesoreria,
        o.estado
    FROM tesoreria.operacion o
    WHERE o.fecha_operacion >= DATE '2026-12-01'
      AND o.fecha_operacion < DATE '2027-01-01'
      AND o.id_operacion IN (
          SELECT DISTINCT id_operacion
          FROM tesoreria.movimientos_contables
      )
) sub
ORDER BY fecha_operacion ASC, clasificacion_tesoreria ASC, id_operacion ASC;

--Saber planilla 10
select 
	concat_ws(' ',e.primer_nombre,e.segundo_nombre,e.apellido_paterno,e.apellido_materno) as nombre_completo,
	ps.mes,
	ps.anio,
	ps.fecha_generacion,
	dn.salario_base_mes,
	dn.bonos,
	dn.otros_descuentos,
	(dn.salario_base_mes + dn.bonos - dn.otros_descuentos) as liquido_pagable,
	ps.estado,
from tesoreria.planilla_sueldos ps
inner join tesoreria.detalle_nomina dn
on ps.id_planilla = dn.id_planilla
inner join tesoreria.empleado e
on e.id_empleado = dn.id_empleado
where ps.id_planilla = 10;