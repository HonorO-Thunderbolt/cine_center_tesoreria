--Usuario
CREATE TABLE usuario (
    id_usuario         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    primer_nombre      VARCHAR(80) NOT NULL,
    segundo_nombre     VARCHAR(60),
    apellido_paterno   VARCHAR(60) NOT NULL,
    apellido_materno   VARCHAR(60),
    correo_electronico VARCHAR(120) NOT NULL UNIQUE,
    telefono           VARCHAR(25),
    rol                VARCHAR(25) NOT NULL DEFAULT 'TESORERO',
    estado             VARCHAR(15) NOT NULL DEFAULT 'ACTIVO',
    fecha_registro     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_nacimiento   DATE NOT NULL,
    ci                 VARCHAR(25) NOT NULL UNIQUE,
    profesion          VARCHAR(60) NOT NULL,
    CONSTRAINT check_usuario_correo CHECK (correo_electronico LIKE '%@gsa.com.bo'),
    CONSTRAINT check_usuario_rol CHECK (rol IN ('TESORERO', 'CONTADOR', 'ADMINISTRADOR', 'CAJERO')),
    CONSTRAINT check_usuario_estado CHECK (estado IN ('ACTIVO', 'INACTIVO', 'BLOQUEADO')),
    CONSTRAINT check_usuario_fechas CHECK (fecha_registro::date >= fecha_nacimiento)
);
--cuenta bancaria empresa
CREATE TABLE cuenta_bancaria_empresa (
    id_cuenta_bancaria_empresa INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario                 INTEGER NOT NULL,
    banco                      VARCHAR(100) NOT NULL,
    alias_cuenta               VARCHAR(100) NOT NULL,
    numero_cuenta              VARCHAR(50) NOT NULL UNIQUE,
    tipo_cuenta                VARCHAR(30) NOT NULL,
    moneda                     VARCHAR(10) NOT NULL DEFAULT 'BOB',
    saldo_actual               NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES usuario(id_usuario)ON DELETE RESTRICT,
    CONSTRAINT check_cuenta_emp_tipo CHECK (tipo_cuenta IN ('CUENTA_CORRIENTE', 'CAJA_AHORRO')),
    CONSTRAINT check_cuenta_emp_moneda CHECK (moneda IN ('BOB', 'USD')),
    CONSTRAINT check_cuenta_emp_saldo CHECK (saldo_actual >= 0)
);
--cuenta bancaria proveedor
CREATE TABLE cuenta_bancaria_proveedor (
    id_cuenta_bancaria_proveedor INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    banco                        VARCHAR(100) NOT NULL,
    alias_cuenta                 VARCHAR(100) NOT NULL,
    numero_cuenta                VARCHAR(50) NOT NULL UNIQUE,
    tipo_cuenta                  VARCHAR(30) NOT NULL,
    es_activa                    BOOLEAN DEFAULT TRUE,
    CONSTRAINT check_cuenta_prov_tipo CHECK (tipo_cuenta IN ('CUENTA_CORRIENTE', 'CAJA_AHORRO'))
);
--planilla sueldos
CREATE TABLE planilla_sueldos (
    id_planilla      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mes              INTEGER NOT NULL,
    anio             INTEGER NOT NULL,
    fecha_generacion DATE NOT NULL DEFAULT CURRENT_DATE,
    estado           VARCHAR(20) NOT NULL DEFAULT 'BORRADOR',
    CONSTRAINT check_planilla_mes CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT check_planilla_anio CHECK (anio >= 2004),
    CONSTRAINT check_planilla_estado CHECK (estado IN ('BORRADOR', 'APROBADA', 'PAGADA'))
);
--empleado
CREATE TABLE empleado (
    id_empleado        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ci                 VARCHAR(25) NOT NULL UNIQUE,
    primer_nombre      VARCHAR(80) NOT NULL,
    segundo_nombre     VARCHAR(60),
    apellido_paterno   VARCHAR(60) NOT NULL,
    apellido_materno   VARCHAR(60),
    fecha_nacimiento   DATE NOT NULL,
    correo_electronico VARCHAR(120) NOT NULL,
    direccion          VARCHAR(200),
    fecha_ingreso      DATE NOT NULL DEFAULT CURRENT_DATE,
    estado             VARCHAR(15) NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT check_empleado_correo CHECK (correo_electronico IS NULL OR correo_electronico LIKE '%@gsa.com.bo'),
    CONSTRAINT check_empleado_fechas CHECK (fecha_ingreso >= fecha_nacimiento),
    CONSTRAINT check_empleado_estado CHECK (estado IN ('ACTIVO', 'INACTIVO', 'BAJA'))
);
--provedor
CREATE TABLE proveedor (
    id_proveedor                 INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cuenta_bancaria_proveedor INTEGER NOT NULL,
    razon_social                 VARCHAR(150) NOT NULL,
    nit                          VARCHAR(30) NOT NULL UNIQUE,
    correo_electronico           VARCHAR(120) NOT NULL,
    CONSTRAINT check_proveedor_correo CHECK (correo_electronico IS NULL OR correo_electronico LIKE '%@%'),
    CONSTRAINT fk_proveedor
        FOREIGN KEY (id_cuenta_bancaria_proveedor)
        REFERENCES cuenta_bancaria_proveedor(id_cuenta_bancaria_proveedor) ON DELETE RESTRICT
);
--Telefono proveedor 
CREATE TABLE telefono_proveedor (
    id_telefono_proveedor     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_proveedor              INTEGER NOT NULL,
    numero_telefono_proveedor VARCHAR(25) NOT NULL,
    CONSTRAINT fk_telefono_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor) ON DELETE CASCADE,
    CONSTRAINT unique_prov_telefono
        UNIQUE (id_proveedor, numero_telefono_proveedor)
);
--cuenta bancaria empleado
CREATE TABLE cuenta_bancaria_empleado (
    id_cuenta_bancaria_empleado INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_empleado                 INTEGER NOT NULL,
    banco                       VARCHAR(100) NOT NULL,
    numero_cuenta               VARCHAR(50) NOT NULL UNIQUE,
    tipo_cuenta                 VARCHAR(30) NOT NULL,
    es_activa                   BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_cuenta_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE,
    CONSTRAINT check_cuenta_empleado_tipo CHECK (tipo_cuenta IN ('CAJA_AHORRO', 'CUENTA_CORRIENTE')),
    CONSTRAINT check_activa_true_o_null CHECK (es_activa IS TRUE OR es_activa IS NULL),
    CONSTRAINT unique_unica_cuenta_activa UNIQUE (id_empleado, es_activa)
);
--detalle nomina
CREATE TABLE detalle_nomina (
    id_detalle_nomina INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_planilla       INTEGER NOT NULL,
    id_empleado       INTEGER NOT NULL,
    salario_base_mes  NUMERIC(10, 2) NOT NULL,
    bonos             NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    otros_descuentos  NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    observacion       VARCHAR(200),
    CONSTRAINT fk_det_nomina_planilla
        FOREIGN KEY (id_planilla)
        REFERENCES planilla_sueldos(id_planilla) ON DELETE CASCADE,
    CONSTRAINT fk_det_nomina_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT,
    CONSTRAINT unique_empleado_en_planilla UNIQUE (id_planilla, id_empleado),
    CONSTRAINT check_nomina_montos CHECK (
        salario_base_mes > 0 AND bonos >= 0 AND otros_descuentos >= 0
    )
);
--movimiento tesoreria
CREATE TABLE movimiento_tesoreria (
    id_movimiento              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cuenta_bancaria_empresa INTEGER NOT NULL,
    numero_comprobante         VARCHAR(40) NOT NULL UNIQUE,
    tipo_movimiento            VARCHAR(25) NOT NULL,
    fecha_movimiento           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto                      NUMERIC(12, 2) NOT NULL,
    glosa                      VARCHAR(250) NOT NULL,
    estado                     VARCHAR(15) NOT NULL DEFAULT 'EJECUTADO',
    CONSTRAINT fk_mov_cuenta_empresa
        FOREIGN KEY (id_cuenta_bancaria_empresa)
        REFERENCES cuenta_bancaria_empresa(id_cuenta_bancaria_empresa)ON DELETE RESTRICT,
    CONSTRAINT check_movimiento_monto CHECK (monto > 0),
    CONSTRAINT check_movimiento_tipo CHECK (
        tipo_movimiento IN ('PAGO_NOMINA', 'PAGO_PROVEEDOR', 'INGRESO_VENTAS', 'OTRO_EGRESO')
    ),
    CONSTRAINT check_movimiento_estado CHECK (
        estado IN ('EJECUTADO', 'RECHAZADO', 'ANULADO')
    )
);
--venta
CREATE TABLE venta (
    id_venta                   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_empleado                INTEGER,
    id_cuenta_bancaria_empresa INTEGER,
    numero_factura             VARCHAR(40),
    fecha_venta                TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metodo_pago                VARCHAR(20) NOT NULL,
    total_venta                NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    estado                     VARCHAR(15) NOT NULL DEFAULT 'COMPLETADA',
    CONSTRAINT fk_venta_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE SET NULL,
    CONSTRAINT fk_venta_cuenta_empresa
        FOREIGN KEY (id_cuenta_bancaria_empresa)
        REFERENCES cuenta_bancaria_empresa(id_cuenta_bancaria_empresa) ON DELETE SET NULL,
    CONSTRAINT check_venta_metodo CHECK (metodo_pago IN ('EFECTIVO', 'QR', 'TARJETA')),
    CONSTRAINT check_venta_total CHECK (total_venta >= 0),
    CONSTRAINT check_venta_estado CHECK (estado IN ('COMPLETADA', 'ANULADA'))
);
--operacion
CREATE TABLE operacion (
    id_operacion         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_movimiento        INTEGER,
    id_detalle_nomina    INTEGER,
    id_proveedor         INTEGER,
    id_venta             INTEGER,
    tipo_operacion       VARCHAR(25) NOT NULL,
    fecha_operacion      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    referencia           VARCHAR(50),
    estado               VARCHAR(15) NOT NULL DEFAULT 'REGISTRADA',
    CONSTRAINT fk_op_movimiento
        FOREIGN KEY (id_movimiento)
        REFERENCES movimiento_tesoreria(id_movimiento) ON DELETE RESTRICT,
    CONSTRAINT fk_op_detalle_nomina
        FOREIGN KEY (id_detalle_nomina)
        REFERENCES detalle_nomina(id_detalle_nomina) ON DELETE RESTRICT,
    CONSTRAINT fk_op_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor) ON DELETE RESTRICT,
    CONSTRAINT fk_op_venta
        FOREIGN KEY (id_venta)
        REFERENCES venta(id_venta) ON DELETE RESTRICT,
    CONSTRAINT check_operacion_tipo CHECK (
        tipo_operacion IN ('PAGO_NOMINA', 'PAGO_PROVEEDOR', 'INGRESO_VENTAS', 'OTRO_EGRESO')
    ),
    CONSTRAINT check_operacion_estado CHECK (
        estado IN ('REGISTRADA', 'CONTABILIZADA', 'ANULADA')
    ),
    CONSTRAINT check_operacion_origen CHECK (
        (tipo_operacion = 'PAGO_NOMINA' AND id_detalle_nomina IS NOT NULL AND id_proveedor IS NULL AND id_venta IS NULL)
        OR
        (tipo_operacion = 'PAGO_PROVEEDOR' AND id_proveedor IS NOT NULL AND id_detalle_nomina IS NULL AND id_venta IS NULL)
        OR
        (tipo_operacion = 'INGRESO_VENTAS' AND id_venta IS NOT NULL AND id_detalle_nomina IS NULL AND id_proveedor IS NULL)
        OR
        (tipo_operacion = 'OTRO_EGRESO' AND id_detalle_nomina IS NULL AND id_proveedor IS NULL AND id_venta IS NULL)
    )
);
--asiento contable
CREATE TABLE asiento_contable (
    id_asiento_contable INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_asiento      VARCHAR(40) NOT NULL UNIQUE,
    fecha_asiento       DATE NOT NULL DEFAULT CURRENT_DATE,
    glosa               VARCHAR(250) NOT NULL,
    estado              VARCHAR(15) NOT NULL DEFAULT 'CONTABILIZADO',
    CONSTRAINT check_asiento_estado CHECK (
        estado IN ('BORRADOR', 'CONTABILIZADO', 'ANULADO')
    )
);
--movimientos contables
CREATE TABLE movimientos_contables (
    id_movimiento_contable INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_asiento_contable    INTEGER NOT NULL,
    id_operacion           INTEGER NOT NULL,
    cuenta_contable        VARCHAR(120) NOT NULL,
    tipo_movimiento        VARCHAR(10) NOT NULL,
    monto                  NUMERIC(12, 2) NOT NULL,
    CONSTRAINT fk_mov_contable_asiento
        FOREIGN KEY (id_asiento_contable)
        REFERENCES asiento_contable(id_asiento_contable)ON DELETE RESTRICT,
    CONSTRAINT fk_mov_contable_operacion
        FOREIGN KEY (id_operacion)
        REFERENCES operacion(id_operacion) ON DELETE RESTRICT,
    CONSTRAINT check_mov_contable_tipo CHECK (
        tipo_movimiento IN ('DEBITO', 'CREDITO')
    ),
    CONSTRAINT check_mov_contable_monto CHECK (monto > 0)
);