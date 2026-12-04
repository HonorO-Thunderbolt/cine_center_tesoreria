INSERT INTO tesoreria.telefono_proveedor (
			id_proveedor, numero_telefono_proveedor) 
VALUES (1, '70011223');

UPDATE tesoreria.telefono_proveedor 
SET numero_telefono_proveedor = '70099887' 
WHERE numero_telefono_proveedor = '70011223';

DELETE FROM tesoreria.telefono_proveedor 
WHERE numero_telefono_proveedor = '70099887';