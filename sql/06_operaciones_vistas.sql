SET search_path TO tesoreria;

-- OPERACION 1: Registrar una nomina
-- Antes
SELECT *
FROM tesoreria.planilla_sueldos
ORDER BY id_planilla DESC
LIMIT 3;

-- Operacion
INSERT INTO tesoreria.planilla_sueldos (mes, anio, estado, fecha_generacion)
VALUES (12, 2026, 'BORRADOR', CURRENT_TIMESTAMP);

INSERT INTO tesoreria.detalle_nomina (id_planilla, id_empleado, salario_base_mes, bonos, otros_descuentos)
SELECT
    currval(pg_get_serial_sequence('tesoreria.planilla_sueldos', 'id_planilla')),
    id_empleado,
    3500.00,
    0.00,
    0.00
FROM tesoreria.empleado
WHERE id_empleado IN (1, 2);

UPDATE tesoreria.planilla_sueldos
SET estado = 'APROBADA'
WHERE id_planilla = currval(pg_get_serial_sequence('tesoreria.planilla_sueldos', 'id_planilla'));

-- Despues
SELECT *
FROM tesoreria.detalle_nomina
WHERE id_planilla = currval(pg_get_serial_sequence('tesoreria.planilla_sueldos', 'id_planilla'));

-- OPERACION 2: Actualizar saldo de cuenta bancaria
-- Antes
SELECT id_cuenta_bancaria_empresa, alias_cuenta, moneda, saldo_actual
FROM tesoreria.cuenta_bancaria_empresa
WHERE id_cuenta_bancaria_empresa = 1;

-- Operacion
UPDATE tesoreria.cuenta_bancaria_empresa
SET saldo_actual = saldo_actual + 1500.00
WHERE id_cuenta_bancaria_empresa = 1;

-- Despues
SELECT id_cuenta_bancaria_empresa, alias_cuenta, moneda, saldo_actual
FROM tesoreria.cuenta_bancaria_empresa
WHERE id_cuenta_bancaria_empresa = 1;

-- OPERACION 3: Pagar a mas de un empleado de una misma nomina
-- Antes
SELECT id_planilla, estado
FROM tesoreria.planilla_sueldos
WHERE id_planilla = 1;

-- Operacion
INSERT INTO tesoreria.movimiento_tesoreria (
    id_cuenta_bancaria_empresa,
    tipo_movimiento,
    monto,
    estado,
    numero_comprobante,
    glosa
)
VALUES
    (1, 'PAGO_NOMINA', 3500.00, 'EJECUTADO', 'COMP-NOM-001', 'Pago de haberes de planilla - Empleado 1'),
    (1, 'PAGO_NOMINA', 3500.00, 'EJECUTADO', 'COMP-NOM-002', 'Pago de haberes de planilla - Empleado 2');

UPDATE tesoreria.planilla_sueldos
SET estado = 'PAGADA'
WHERE id_planilla = 1;

-- Despues
SELECT *
FROM tesoreria.movimiento_tesoreria
WHERE numero_comprobante IN ('COMP-NOM-001', 'COMP-NOM-002');

SELECT id_planilla, estado
FROM tesoreria.planilla_sueldos
WHERE id_planilla = 1;

------------------------------------------------------------
SET search_path TO tesoreria;

CREATE OR REPLACE VIEW tesoreria.v_resumen_planilla_tesoreria AS
SELECT
    p.id_planilla,
    p.anio,
    p.mes,
    p.estado AS estado_planilla,
    COUNT(dn.id_detalle_nomina) AS cantidad_empleados,
    COALESCE(SUM(dn.salario_base_mes + dn.bonos - dn.otros_descuentos), 0) AS total_neto_pagar
FROM tesoreria.planilla_sueldos AS p
LEFT JOIN tesoreria.detalle_nomina AS dn
    ON p.id_planilla = dn.id_planilla
GROUP BY
    p.id_planilla,
    p.anio,
    p.mes,
    p.estado
ORDER BY
    p.anio DESC,
    p.mes DESC,
    p.id_planilla DESC;
-- Verificación de la vista
SELECT * FROM tesoreria.v_resumen_planilla_tesoreria;

---
CREATE OR REPLACE VIEW tesoreria.empleados_sin_pagar AS
SELECT
    ps.id_planilla,
    ps.anio,
    ps.mes,
    ps.estado AS estado_planilla,
    e.id_empleado,
    e.ci,
    e.primer_nombre || ' ' || e.apellido_paterno AS empleado,
    dn.salario_base_mes,
    dn.bonos,
    dn.otros_descuentos,
    (
        COALESCE(dn.salario_base_mes, 0)
        + COALESCE(dn.bonos, 0)
        - COALESCE(dn.otros_descuentos, 0)
    ) AS neto_a_pagar
FROM tesoreria.detalle_nomina dn
JOIN tesoreria.planilla_sueldos ps
    ON dn.id_planilla = ps.id_planilla
JOIN tesoreria.empleado e
    ON dn.id_empleado = e.id_empleado
WHERE UPPER(ps.estado) <> 'PAGADA'
  AND NOT EXISTS (
      SELECT 1
      FROM tesoreria.movimiento_tesoreria mt
      WHERE mt.tipo_movimiento = 'PAGO_NOMINA'
        AND UPPER(mt.estado) = 'EJECUTADO'
        AND (
            mt.glosa ILIKE '%' || e.ci || '%'
            OR mt.glosa ILIKE '%' || (e.primer_nombre || ' ' || e.apellido_paterno) || '%'
        )
        AND EXTRACT(MONTH FROM mt.fecha_movimiento) = ps.mes
        AND EXTRACT(YEAR FROM mt.fecha_movimiento) = ps.anio
  )
ORDER BY
    ps.anio DESC,
    ps.mes DESC,
    empleado ASC;
---
CREATE OR REPLACE VIEW tesoreria.proveedores_sin_pagar AS
SELECT
    p.id_proveedor,
    p.nit,
    p.razon_social AS proveedor,
    'SIN_PAGAR' AS estado_pago,
    0.00::NUMERIC(12,2) AS monto_pendiente
FROM tesoreria.proveedor p
WHERE NOT EXISTS (
    SELECT 1
    FROM tesoreria.movimiento_tesoreria mt
    WHERE mt.tipo_movimiento = 'PAGO_PROVEEDOR'
      AND UPPER(mt.estado) = 'EJECUTADO'
      AND (
          (p.nit IS NOT NULL AND mt.glosa ILIKE '%' || p.nit || '%')
          OR mt.glosa ILIKE '%' || p.razon_social || '%'
      )
      AND EXTRACT(MONTH FROM mt.fecha_movimiento) = EXTRACT(MONTH FROM CURRENT_DATE)
      AND EXTRACT(YEAR FROM mt.fecha_movimiento) = EXTRACT(YEAR FROM CURRENT_DATE)
)
ORDER BY proveedor ASC;