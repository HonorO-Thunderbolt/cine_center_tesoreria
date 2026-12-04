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