INSERT INTO tesoreria.telefono_proveedor (
			id_proveedor, numero_telefono_proveedor) 
VALUES (999999, '77712345');

INSERT INTO tesoreria.detalle_nomina (
			id_planilla, id_empleado, salario_base_mes, bonos, otros_descuentos) 
VALUES (1, 1, -500.00, 0.00, 0.00);

INSERT INTO tesoreria.cuenta_bancaria_empresa (
			alias_cuenta, banco, numero_cuenta, tipo_cuenta, moneda, saldo_actual) 
VALUES ('Duplicada', 'BNB', '1000000001', 'CORRIENTE', 'BOB', 1000.00);