SET search_path TO tesoreria;

-- 1. Usuarios (3 filas: id_usuario 1..3)
INSERT INTO usuario (
    primer_nombre, segundo_nombre, apellido_paterno, apellido_materno,
    correo_electronico, telefono, rol, estado, fecha_nacimiento, ci, profesion
) VALUES
    ('Yamil', NULL, 'Honor', 'Rodriguez', 'yhonor@gsa.com.bo', '76805488', 'TESORERO', 'ACTIVO', '1994-06-18', '6248910 SC', 'Economista'),
    ('Valeria', NULL, 'Suárez', 'Roca', 'vsuarez@gsa.com.bo', '71593482', 'CONTADOR', 'ACTIVO', '1991-11-03', '5891423 SC', 'Auditora Financiera'),
    ('Carlos', 'Eduardo', 'Vargas', 'Terrazas', 'cvargas@gsa.com.bo', '69024177', 'ADMINISTRADOR', 'ACTIVO', '1988-02-27', '4738291 LP', 'Administrador de Empresas');

-- 2. Cuentas bancarias de la empresa (3 filas: id_cuenta_bancaria_empresa 1..3)
INSERT INTO cuenta_bancaria_empresa (
    id_usuario, banco, alias_cuenta, numero_cuenta, tipo_cuenta, moneda, saldo_actual
) VALUES
    (1, 'Banco Bisa', 'Tesoreria Principal BOB', '4058192014', 'CUENTA_CORRIENTE', 'BOB', 185000.00),
    (1, 'Banco Bisa', 'Tesoreria Reservas USD', '4058199821', 'CAJA_AHORRO', 'USD', 12450.00),
    (2, 'Banco Mercantil Santa Cruz', 'Recaudacion Salas BOB', '1029485761', 'CUENTA_CORRIENTE', 'BOB', 94320.50);

-- 3. Cuentas bancarias de proveedores (17 filas: id_cuenta_bancaria_proveedor 1..17)
INSERT INTO cuenta_bancaria_proveedor (
    banco, alias_cuenta, numero_cuenta, tipo_cuenta, es_activa
) VALUES
    ('Banco Nacional de Bolivia', 'Distribuidora Confiteria BNB', '3501129840', 'CUENTA_CORRIENTE', TRUE),
    ('Banco de Credito BCP', 'Insumos Proyeccion BCP', '2018847319', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Ganadero', 'Bebidas y Refrescos Ganadero', '5102938471', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Bisa', 'Bebidas y Refrescos Bisa', '4059182736', 'CAJA_AHORRO', FALSE),
    ('Banco Union', 'Limpieza y Mantenimiento Union', '100004829173', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Económico', 'Publicidad y Carteleria Economico', '7019283746', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Solidario', 'Soporte Tecnico y POS Sol', '8847362519', 'CAJA_AHORRO', TRUE),
    ('Banco Nacional de Bolivia', 'Audio y Acustica BNB', '3502284910', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Ganadero', 'Climatizacion Salas Ganadero', '5104491827', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Bisa', 'Seguridad y Vigilancia Bisa', '4059928174', 'CAJA_AHORRO', TRUE),
    ('Banco Mercantil Santa Cruz', 'Papeleria y Caja BMSC', '1027739182', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Union', 'Repuestos Proyectores Union', '100009182734', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Económico', 'Marketing Digital Economico', '7014482910', 'CAJA_AHORRO', TRUE),
    ('Banco Solidario', 'Ferreteria y Obras Sol', '8841192837', 'CUENTA_CORRIENTE', TRUE),
    ('Banco de Credito BCP', 'Software y Licencias BCP', '2019938471', 'CUENTA_CORRIENTE', TRUE),
    ('Banco Ganadero', 'Transporte de Valores Ganadero', '5108827364', 'CAJA_AHORRO', FALSE),
    ('Banco Nacional de Bolivia', 'Uniformes y Textiles BNB', '3506619283', 'CAJA_AHORRO', TRUE);

-- 4. Planillas de sueldos (4 filas: id_planilla 1..4)
INSERT INTO planilla_sueldos (
    mes, anio, fecha_generacion, estado
) VALUES
    (11, 2026, '2026-11-28', 'APROBADA'),
    (10, 2026, '2026-10-29', 'PAGADA'),
    (9, 2026, '2026-09-29', 'PAGADA'),
    (12, 2026, '2026-12-03', 'BORRADOR');

-- 5. Empleados (18 filas: id_empleado 1..18)
INSERT INTO empleado (
    ci, primer_nombre, segundo_nombre, apellido_paterno, apellido_materno,
    fecha_nacimiento, correo_electronico, direccion, fecha_ingreso, estado
) VALUES
    ('7684129 SC', 'Lucía', 'Fernanda', 'Paz', 'Salazar', '1992-08-14', 'lpaz@gsa.com.bo', 'Av. Roca y Coronado #240', '2015-03-10', 'ACTIVO'),
    ('8129456 SC', 'Mateo', 'José', 'Chávez', 'Limpias', '1996-01-22', 'mchavez@gsa.com.bo', 'Calle Beni #115', '2019-07-01', 'ACTIVO'),
    ('6945182 SC', 'Camila', NULL, 'Cuéllar', 'Justiniano', '1990-12-09', 'ccuellar@gsa.com.bo', 'Av. San Martín #480', '2014-05-15', 'ACTIVO'),
    ('7341902 SC', 'Diego', 'Alejandro', 'Hurtado', 'Ribera', '1993-04-11', 'dhurtado@gsa.com.bo', 'Barrio Equipetrol, Calle 4 Este', '2017-02-15', 'ACTIVO'),
    ('8451290 SC', 'Sofía', 'Belén', 'Antelo', 'Saucedo', '1997-09-05', 'santelo@gsa.com.bo', 'Av. Busch #620', '2020-01-20', 'ACTIVO'),
    ('6192834 SC', 'Bruno', NULL, 'Rivero', 'Añez', '1991-03-19', 'brivero@gsa.com.bo', 'Calle Junín #310', '2016-08-01', 'ACTIVO'),
    ('7890123 SC', 'Natalia', 'Andrea', 'Gutiérrez', 'Vaca', '1994-12-28', 'ngutierrez@gsa.com.bo', 'Av. Grigotá #790', '2018-04-10', 'ACTIVO'),
    ('8901234 SC', 'Sebastián', 'Mauricio', 'Paniagua', 'Justiniano', '1998-07-16', 'spaniagua@gsa.com.bo', 'Plan 3000, Av. Moscú #55', '2021-03-15', 'ACTIVO'),
    ('5678901 SC', 'Paola', 'Michelle', 'Cronenbold', 'Mendoza', '1989-05-23', 'pcronenbold@gsa.com.bo', 'Av. Alemana #1020', '2013-09-01', 'ACTIVO'),
    ('7234567 SC', 'Javier', 'Enrique', 'Soliz', 'Torrico', '1995-10-30', 'jsoliz@gsa.com.bo', 'Calle Suárez Arana #205', '2019-11-04', 'ACTIVO'),
    ('8345678 SC', 'Gabriela', NULL, 'Parada', 'Castellanos', '1999-02-14', 'gparada@gsa.com.bo', 'Av. Banzer 4to Anillo #88', '2022-02-01', 'ACTIVO'),
    ('6456789 SC', 'Rodrigo', 'Sebastián', 'Núñez', 'Ortiz', '1992-06-07', 'rnunez@gsa.com.bo', 'Barrio Hamacas, Calle 2', '2016-05-16', 'ACTIVO'),
    ('7567890 SC', 'Mariana', 'Isabel', 'Velasco', 'Salvatierra', '1993-11-21', 'mvelasco@gsa.com.bo', 'Av. Irala #345', '2018-09-10', 'ACTIVO'),
    ('8678901 SC', 'Andrés', 'Felipe', 'Landívar', 'Roca', '1997-01-09', 'alandivar@gsa.com.bo', 'Calle Ballivián #190', '2021-06-01', 'ACTIVO'),
    ('5789012 SC', 'Daniela', 'Sofía', 'Serrate', 'Vargas', '1990-08-26', 'dserrate@gsa.com.bo', 'Av. Velarde #512', '2015-01-12', 'ACTIVO'),
    ('6890123 SC', 'Hernán', NULL, 'Ayala', 'Medina', '1992-04-03', 'hayala@gsa.com.bo', 'Av. Virgen de Cotoca #410', '2017-10-02', 'INACTIVO'),
    ('7901234 SC', 'Carla', 'Verónica', 'Lijerón', 'Paz', '1996-05-18', 'clijeron@gsa.com.bo', 'Calle René Moreno #630', '2020-08-17', 'ACTIVO'),
    ('6012345 SC', 'Óscar', 'Eduardo', 'Barba', 'Suárez', '1988-10-12', 'obarba@gsa.com.bo', 'Av. Doble Vía La Guardia #900', '2014-11-03', 'BAJA');

-- 6. Proveedores (16 filas: id_proveedor 1..16)
INSERT INTO proveedor (
    id_cuenta_bancaria_proveedor, razon_social, nit, correo_electronico
) VALUES
    (1, 'Distribuidora Oriente Snacks S.R.L.', '204891029', 'ventas@orientesnacks.com.bo'),
    (2, 'TecnoCine Equipos y Suministros S.A.', '3198475014', 'contacto@tecnocine.com.bo'),
    (3, 'Embotelladora del Oriente S.A.', '1028394015', 'cobranzas@embotelladoraoriente.com.bo'),
    (5, 'Servicios de Limpieza Integral Sur S.R.L.', '4491827360', 'administracion@limpiezasur.com.bo'),
    (6, 'Gráfica y Publicidad Impacto E.I.R.L.', '5582910472', 'diseno@impactopublicidad.com.bo'),
    (7, 'Sistemas y Redes Andinas S.R.L.', '6671829304', 'soporte@redesandinas.com.bo'),
    (8, 'Sonido y Acústica del Sur S.R.L.', '7781920451', 'proyectos@sonidosur.com.bo'),
    (9, 'ClimaTech Ingeniería y Aire S.A.', '8892013462', 'climatizacion@climatech.com.bo'),
    (10, 'Seguridad Privada Oriente S.R.L.', '9903124573', 'operaciones@seguridadoriente.com.bo'),
    (11, 'Papelería y Suministros Santa Cruz S.R.L.', '1122334455', 'pedidos@papeleriascz.com.bo'),
    (12, 'Óptica y Repuestos Cinematográficos S.A.', '2233445566', 'repuestos@opticacine.com.bo'),
    (13, 'Agencia Creativa 3er Anillo E.I.R.L.', '3344556677', 'cuentas@creativa3anillo.com.bo'),
    (14, 'Ferretería y Materiales Constructora del Este', '4455667788', 'ventas@ferreteriaeste.com.bo'),
    (15, 'Soluciones de Software Corporativo S.R.L.', '5566778899', 'facturacion@softcorp.com.bo'),
    (16, 'Textiles y Confecciones Cruceñas S.R.L.', '6677889900', 'comercial@textilescrucenos.com.bo'),
    (17, 'Logística y Custodia Comercial S.A.', '7788990011', 'custodia@logisticacomer.com.bo');

-- 7. Teléfonos de proveedores (23 filas)
INSERT INTO telefono_proveedor (
    id_proveedor, numero_telefono_proveedor
) VALUES
    (1, '33458910'),
    (1, '76019283'),
    (2, '33671204'),
    (2, '72184950'),
    (3, '34618290'),
    (3, '78901234'),
    (3, '69112233'),
    (4, '35291048'),
    (4, '71029384'),
    (5, '33891245'),
    (5, '76543210'),
    (6, '34109283'),
    (6, '68776655'),
    (7, '34291827'),
    (7, '76112233'),
    (8, '33981726'),
    (8, '72001122'),
    (9, '35109281'),
    (10, '33491029'),
    (11, '78445566'),
    (12, '34609182'),
    (13, '69008877'),
    (14, '71554433');

-- 8. Cuentas bancarias de empleados (es_activa TRUE o NULL por check_activa_true_o_null y unique_unica_cuenta_activa)
INSERT INTO cuenta_bancaria_empleado (
    id_empleado, banco, numero_cuenta, tipo_cuenta, es_activa
) VALUES
    (1, 'Banco Bisa', '4059912301', 'CAJA_AHORRO', TRUE),
    (2, 'Banco Bisa', '4059948120', 'CAJA_AHORRO', TRUE),
    (3, 'Banco Bisa', '4059976543', 'CAJA_AHORRO', TRUE),
    (4, 'Banco Bisa', '4059981101', 'CAJA_AHORRO', TRUE),
    (5, 'Banco Mercantil Santa Cruz', '1029918202', 'CAJA_AHORRO', TRUE),
    (6, 'Banco Bisa', '4059981103', 'CAJA_AHORRO', TRUE),
    (7, 'Banco Nacional de Bolivia', '3509918204', 'CAJA_AHORRO', TRUE),
    (8, 'Banco Ganadero', '5109918205', 'CAJA_AHORRO', TRUE),
    (9, 'Banco Bisa', '4059981106', 'CUENTA_CORRIENTE', TRUE),
    (10, 'Banco de Credito BCP', '2019918207', 'CAJA_AHORRO', TRUE),
    (11, 'Banco Union', '100009918208', 'CAJA_AHORRO', TRUE),
    (12, 'Banco Económico', '7019918209', 'CAJA_AHORRO', TRUE),
    (13, 'Banco Bisa', '4059981110', 'CAJA_AHORRO', TRUE),
    (14, 'Banco Mercantil Santa Cruz', '1029918211', 'CAJA_AHORRO', TRUE),
    (15, 'Banco Bisa', '4059981112', 'CUENTA_CORRIENTE', TRUE),
    (16, 'Banco Solidario', '8849918213', 'CAJA_AHORRO', TRUE),
    (17, 'Banco Ganadero', '5109918214', 'CAJA_AHORRO', TRUE),
    (18, 'Banco Nacional de Bolivia', '3509918215', 'CAJA_AHORRO', TRUE),
    (1, 'Banco Mercantil Santa Cruz', '1029988771', 'CAJA_AHORRO', NULL),
    (9, 'Banco Nacional de Bolivia', '3509988772', 'CUENTA_CORRIENTE', NULL);

-- 9. Detalle de nómina (21 filas: id_detalle_nomina 1..21)
INSERT INTO detalle_nomina (
    id_planilla, id_empleado, salario_base_mes, bonos, otros_descuentos, observacion
) VALUES
    (1, 1, 4800.00, 720.00, 610.08, 'Cierre noviembre 2026'),
    (1, 2, 4200.00, 210.00, 533.82, 'Turno noche salas'),
    (1, 3, 5200.00, 1040.00, 660.92, 'Bono metas candy bar'),
    (2, 1, 4800.00, 720.00, 610.08, 'Planilla octubre pagada'),
    (2, 2, 4200.00, 210.00, 533.82, 'Planilla octubre pagada'),
    (2, 3, 5200.00, 1040.00, 660.92, 'Planilla octubre pagada'),
    (2, 4, 4100.00, 410.00, 521.11, 'Planilla octubre pagada'),
    (2, 5, 3850.00, 192.50, 489.34, 'Planilla octubre pagada'),
    (2, 6, 5100.00, 765.00, 648.21, 'Planilla octubre pagada'),
    (3, 7, 4950.00, 495.00, 629.15, 'Planilla septiembre pagada'),
    (3, 8, 3500.00, 175.00, 444.85, 'Planilla septiembre pagada'),
    (3, 9, 6200.00, 1240.00, 788.02, 'Planilla septiembre pagada'),
    (3, 10, 5300.00, 530.00, 673.63, 'Planilla septiembre pagada'),
    (3, 11, 3600.00, 180.00, 457.56, 'Planilla septiembre pagada'),
    (3, 12, 4500.00, 675.00, 571.95, 'Planilla septiembre pagada'),
    (4, 13, 4700.00, 470.00, 597.37, 'Borrador diciembre'),
    (4, 14, 3900.00, 195.00, 495.69, 'Borrador diciembre'),
    (4, 15, 5400.00, 810.00, 686.34, 'Borrador diciembre'),
    (4, 16, 4000.00, 0.00, 508.40, 'Sin bonos por inactividad'),
    (4, 17, 3800.00, 190.00, 482.98, 'Borrador diciembre'),
    (4, 18, 5800.00, 870.00, 737.18, 'Borrador diciembre');

-- 10. Movimientos de tesorería (14 filas: id_movimiento 1..14)
INSERT INTO movimiento_tesoreria (
    id_cuenta_bancaria_empresa, numero_comprobante, tipo_movimiento,
    fecha_movimiento, monto, glosa, estado
) VALUES
    (1, 'COMP-2026-00101', 'PAGO_NOMINA', '2026-11-30 10:15:00', 4909.92, 'Pago haberes detalle nomina 1 noviembre 2026', 'EJECUTADO'),
    (1, 'COMP-2026-00102', 'PAGO_PROVEEDOR', '2026-11-30 14:20:00', 8500.00, 'Pago a Distribuidora Oriente Snacks S.R.L.', 'EJECUTADO'),
    (1, 'COMP-2026-00103', 'PAGO_PROVEEDOR', '2026-10-30 11:20:00', 6200.00, 'Pago a Embotelladora del Oriente S.A.', 'EJECUTADO'),
    (1, 'COMP-2026-00104', 'PAGO_NOMINA', '2026-10-30 15:00:00', 3875.90, 'Pago haberes detalle nomina 4 octubre 2026', 'EJECUTADO'),
    (3, 'COMP-2026-00105', 'INGRESO_VENTAS', '2026-10-30 22:10:00', 7840.00, 'Deposito recaudacion fin de semana octubre', 'EJECUTADO'),
    (1, 'COMP-2026-00106', 'PAGO_PROVEEDOR', '2026-09-30 09:45:00', 4350.00, 'Pago a Servicios de Limpieza Integral Sur S.R.L.', 'EJECUTADO'),
    (1, 'COMP-2026-00107', 'PAGO_NOMINA', '2026-09-30 14:30:00', 4815.85, 'Pago haberes detalle nomina 10 septiembre 2026', 'EJECUTADO'),
    (3, 'COMP-2026-00108', 'INGRESO_VENTAS', '2026-09-30 21:55:00', 5910.50, 'Deposito recaudacion taquilla y candy septiembre', 'EJECUTADO'),
    (2, 'COMP-2026-00109', 'PAGO_PROVEEDOR', '2026-12-01 10:05:00', 3100.00, 'Pago repuestos proyectores en moneda USD', 'EJECUTADO'),
    (3, 'COMP-2026-00110', 'INGRESO_VENTAS', '2026-12-01 22:30:00', 8120.00, 'Recaudacion ventas martes cine', 'EJECUTADO'),
    (1, 'COMP-2026-00111', 'PAGO_PROVEEDOR', '2026-12-02 11:40:00', 2890.00, 'Pago a Gráfica y Publicidad Impacto E.I.R.L.', 'RECHAZADO'),
    (3, 'COMP-2026-00112', 'INGRESO_VENTAS', '2026-12-02 21:15:00', 5540.00, 'Recaudacion ventas miercoles', 'EJECUTADO'),
    (1, 'COMP-2026-00113', 'PAGO_PROVEEDOR', '2026-12-03 16:10:00', 4750.00, 'Pago a Sonido y Acústica del Sur S.R.L.', 'EJECUTADO'),
    (3, 'COMP-2026-00114', 'OTRO_EGRESO', '2026-12-03 22:05:00', 1250.00, 'Ajuste operativo de caja chica', 'ANULADO');

-- 11. Ventas (14 filas: id_venta 1..14)
INSERT INTO venta (
    id_empleado, id_cuenta_bancaria_empresa, numero_factura,
    fecha_venta, metodo_pago, total_venta, estado
) VALUES
    (1, 3, 'FAC-001-000101', '2026-11-30 21:40:00', 'QR', 6450.00, 'COMPLETADA'),
    (2, 3, 'FAC-001-000102', '2026-12-01 20:15:00', 'TARJETA', 4920.00, 'COMPLETADA'),
    (4, 3, 'FAC-001-000103', '2026-10-30 21:50:00', 'EFECTIVO', 7840.00, 'COMPLETADA'),
    (5, 3, 'FAC-001-000104', '2026-10-31 22:20:00', 'QR', 9150.00, 'COMPLETADA'),
    (1, 3, 'FAC-001-000105', '2026-09-30 21:30:00', 'TARJETA', 5910.50, 'COMPLETADA'),
    (11, 3, 'FAC-001-000106', '2026-10-01 20:45:00', 'EFECTIVO', 6320.00, 'COMPLETADA'),
    (14, 3, 'FAC-001-000107', '2026-12-01 22:10:00', 'QR', 8120.00, 'COMPLETADA'),
    (15, 3, 'FAC-001-000108', '2026-12-02 19:50:00', 'EFECTIVO', 3480.00, 'COMPLETADA'),
    (17, 3, 'FAC-001-000109', '2026-12-02 21:05:00', 'TARJETA', 5540.00, 'COMPLETADA'),
    (1, 3, 'FAC-001-000110', '2026-12-03 18:40:00', 'QR', 4190.00, 'COMPLETADA'),
    (4, 3, 'FAC-001-000111', '2026-12-03 21:55:00', 'TARJETA', 6980.00, 'COMPLETADA'),
    (5, 3, 'FAC-001-000112', '2026-12-03 22:25:00', 'EFECTIVO', 2760.00, 'COMPLETADA'),
    (14, 3, 'FAC-001-000113', '2026-11-29 21:10:00', 'QR', 7310.00, 'COMPLETADA'),
    (15, 3, 'FAC-001-000114', '2026-11-29 22:00:00', 'EFECTIVO', 1850.00, 'ANULADA');

-- 12. Operaciones (15 filas: id_operacion 1..15, cumpliendo check_operacion_origen)
INSERT INTO operacion (
    id_movimiento, id_detalle_nomina, id_proveedor, id_venta,
    tipo_operacion, fecha_operacion, referencia, estado
) VALUES
    (1, 1, NULL, NULL, 'PAGO_NOMINA', '2026-11-30 10:16:00', 'OP-NOM-2026-01', 'CONTABILIZADA'),
    (2, NULL, 1, NULL, 'PAGO_PROVEEDOR', '2026-11-30 14:22:00', 'OP-PRV-2026-01', 'CONTABILIZADA'),
    (NULL, NULL, NULL, 1, 'INGRESO_VENTAS', '2026-11-30 21:45:00', 'OP-VTA-2026-01', 'CONTABILIZADA'),
    (3, NULL, 3, NULL, 'PAGO_PROVEEDOR', '2026-10-30 11:25:00', 'OP-PRV-2026-02', 'CONTABILIZADA'),
    (4, 4, NULL, NULL, 'PAGO_NOMINA', '2026-10-30 15:05:00', 'OP-NOM-2026-02', 'CONTABILIZADA'),
    (5, NULL, NULL, 3, 'INGRESO_VENTAS', '2026-10-30 22:15:00', 'OP-VTA-2026-02', 'CONTABILIZADA'),
    (6, NULL, 4, NULL, 'PAGO_PROVEEDOR', '2026-09-30 09:50:00', 'OP-PRV-2026-03', 'CONTABILIZADA'),
    (7, 10, NULL, NULL, 'PAGO_NOMINA', '2026-09-30 14:35:00', 'OP-NOM-2026-03', 'CONTABILIZADA'),
    (8, NULL, NULL, 5, 'INGRESO_VENTAS', '2026-09-30 22:00:00', 'OP-VTA-2026-03', 'CONTABILIZADA'),
    (9, NULL, 11, NULL, 'PAGO_PROVEEDOR', '2026-12-01 10:10:00', 'OP-PRV-2026-04', 'CONTABILIZADA'),
    (10, NULL, NULL, 7, 'INGRESO_VENTAS', '2026-12-01 22:35:00', 'OP-VTA-2026-04', 'CONTABILIZADA'),
    (11, NULL, 5, NULL, 'PAGO_PROVEEDOR', '2026-12-02 11:45:00', 'OP-PRV-2026-05', 'REGISTRADA'),
    (12, NULL, NULL, 9, 'INGRESO_VENTAS', '2026-12-02 21:20:00', 'OP-VTA-2026-05', 'CONTABILIZADA'),
    (13, NULL, 7, NULL, 'PAGO_PROVEEDOR', '2026-12-03 16:15:00', 'OP-PRV-2026-06', 'CONTABILIZADA'),
    (14, NULL, NULL, NULL, 'OTRO_EGRESO', '2026-12-03 22:10:00', 'OP-EGR-2026-01', 'ANULADA');

-- 13. Asientos contables (15 filas: id_asiento_contable 1..15)
INSERT INTO asiento_contable (
    numero_asiento, fecha_asiento, glosa, estado
) VALUES
    ('AST-2026-0045', '2026-11-30', 'Registro de pago de planilla noviembre 2026', 'CONTABILIZADO'),
    ('AST-2026-0046', '2026-11-30', 'Registro de pago a proveedor confitería', 'CONTABILIZADO'),
    ('AST-2026-0047', '2026-11-30', 'Registro de ingreso por ventas del día', 'CONTABILIZADO'),
    ('AST-2026-0048', '2026-10-30', 'Registro de pago a proveedor de bebidas', 'CONTABILIZADO'),
    ('AST-2026-0049', '2026-10-30', 'Registro de pago de planilla octubre 2026', 'CONTABILIZADO'),
    ('AST-2026-0050', '2026-10-30', 'Registro de ingreso por ventas fin de semana octubre', 'CONTABILIZADO'),
    ('AST-2026-0051', '2026-09-30', 'Registro de pago a proveedor de limpieza', 'CONTABILIZADO'),
    ('AST-2026-0052', '2026-09-30', 'Registro de pago de planilla septiembre 2026', 'CONTABILIZADO'),
    ('AST-2026-0053', '2026-09-30', 'Registro de ingreso por ventas septiembre', 'CONTABILIZADO'),
    ('AST-2026-0054', '2026-12-01', 'Registro de pago de repuestos proyectores USD', 'CONTABILIZADO'),
    ('AST-2026-0055', '2026-12-01', 'Registro de ingreso por ventas martes cine', 'CONTABILIZADO'),
    ('AST-2026-0056', '2026-12-02', 'Registro pendiente de pago a proveedor publicidad', 'BORRADOR'),
    ('AST-2026-0057', '2026-12-02', 'Registro de ingreso por ventas miercoles', 'CONTABILIZADO'),
    ('AST-2026-0058', '2026-12-03', 'Registro de pago a proveedor sonido y acustica', 'CONTABILIZADO'),
    ('AST-2026-0059', '2026-12-03', 'Registro de anulacion de ajuste de caja chica', 'ANULADO');

-- 14. Movimientos contables (30 filas: id_asiento_contable e id_operacion 1..15)
INSERT INTO movimientos_contables (
    id_asiento_contable, id_operacion, cuenta_contable, tipo_movimiento, monto
) VALUES
    (1, 1, '5101-Sueldos y Salarios', 'DEBITO', 4909.92),
    (1, 1, '1101-Banco Bisa BOB', 'CREDITO', 4909.92),
    (2, 2, '5105-Insumos Confiteria', 'DEBITO', 8500.00),
    (2, 2, '1101-Banco Bisa BOB', 'CREDITO', 8500.00),
    (3, 3, '1102-Banco Mercantil BOB', 'DEBITO', 6450.00),
    (3, 3, '4101-Ingresos por Ventas', 'CREDITO', 6450.00),
    (4, 4, '5106-Bebidas y Refrescos', 'DEBITO', 6200.00),
    (4, 4, '1101-Banco Bisa BOB', 'CREDITO', 6200.00),
    (5, 5, '5101-Sueldos y Salarios', 'DEBITO', 3875.90),
    (5, 5, '1101-Banco Bisa BOB', 'CREDITO', 3875.90),
    (6, 6, '1102-Banco Mercantil BOB', 'DEBITO', 7840.00),
    (6, 6, '4101-Ingresos por Ventas', 'CREDITO', 7840.00),
    (7, 7, '5107-Limpieza y Mantenimiento', 'DEBITO', 4350.00),
    (7, 7, '1101-Banco Bisa BOB', 'CREDITO', 4350.00),
    (8, 8, '5101-Sueldos y Salarios', 'DEBITO', 4815.85),
    (8, 8, '1101-Banco Bisa BOB', 'CREDITO', 4815.85),
    (9, 9, '1102-Banco Mercantil BOB', 'DEBITO', 5910.50),
    (9, 9, '4101-Ingresos por Ventas', 'CREDITO', 5910.50),
    (10, 10, '5108-Repuestos y Mantenimiento Proyeccion', 'DEBITO', 3100.00),
    (10, 10, '1103-Banco Bisa USD', 'CREDITO', 3100.00),
    (11, 11, '1102-Banco Mercantil BOB', 'DEBITO', 8120.00),
    (11, 11, '4101-Ingresos por Ventas', 'CREDITO', 8120.00),
    (12, 12, '5109-Publicidad y Marketing', 'DEBITO', 2890.00),
    (12, 12, '2101-Cuentas por Pagar Proveedores', 'CREDITO', 2890.00),
    (13, 13, '1102-Banco Mercantil BOB', 'DEBITO', 5540.00),
    (13, 13, '4101-Ingresos por Ventas', 'CREDITO', 5540.00),
    (14, 14, '5108-Repuestos y Mantenimiento Proyeccion', 'DEBITO', 4750.00),
    (14, 14, '1101-Banco Bisa BOB', 'CREDITO', 4750.00),
    (15, 15, '2102-Otras Obligaciones', 'DEBITO', 1250.00),
    (15, 15, '1102-Banco Mercantil BOB', 'CREDITO', 1250.00);