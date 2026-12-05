import tkinter as tk
from tkinter import messagebox, ttk
import psycopg

DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "dbname": "Cine_Center",
    "user": "postgres",
    "password": "MatiasUCB",
}


def conectar():
  conn = psycopg.connect(**DB_CONFIG)
  with conn.cursor() as cur:
    cur.execute("SET search_path TO tesoreria;")
  conn.commit()
  return conn


class AppTesoreria:

  def __init__(self, root):
    self.root = root
    self.root.title("Sistema de Tesorería - Cine Center")
    self.root.geometry("1460x540")

    # Barra superior de acciones
    frame_botones = tk.Frame(root, padx=10, pady=10)
    frame_botones.pack(fill="x")

    tk.Button(
        frame_botones,
        text="1. Ver Resumen Planillas",
        command=self.ver_resumen,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="2. Registrar Nómina",
        command=self.abrir_ventana_nomina,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="3. Actualizar Saldo Cuenta",
        command=self.abrir_ventana_saldo,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="4. Pagar Empleados (Glosa)",
        command=self.abrir_ventana_pago,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="5. Pagar a empleado en especifico",
        command=self.abrir_ventana_empleado,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="6. Actualizar Nómina",
        command=self.abrir_ventana_nomina_actualizar,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="7. Pagar Proveedores",
        command=self.abrir_ventana_pago_proveedores,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="8. Empleados Sin Pagar",
        command=self.abrir_ventana_sin_pagar,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="9. Proveedores Sin Pagar",
        command=self.abrir_ventana_proveedores_sin_pagar,
    ).pack(side="left", padx=5)
    tk.Button(
        frame_botones,
        text="10. Pagar a proveedor en especifico",
        command=self.abrir_ventana_proveedor_especifico,
    ).pack(side="left", padx=5)

    # Tabla principal (Vista v_resumen_planilla_tesoreria)
    columnas = (
        "id_planilla",
        "anio",
        "mes",
        "estado_planilla",
        "cantidad_empleados",
        "total_neto_pagar",
    )
    self.tabla = ttk.Treeview(root, columns=columnas, show="headings", height=16)

    encabezados = {
        "id_planilla": "ID PLANILLA",
        "anio": "AÑO",
        "mes": "MES",
        "estado_planilla": "ESTADO",
        "cantidad_empleados": "EMPLEADOS",
        "total_neto_pagar": "TOTAL NETO",
    }
    for col in columnas:
      self.tabla.heading(col, text=encabezados[col])
      self.tabla.column(col, width=130, anchor="center")

    scrollbar = ttk.Scrollbar(root, orient="vertical", command=self.tabla.yview)
    self.tabla.configure(yscrollcommand=scrollbar.set)

    self.tabla.pack(side="left", fill="both", expand=True, padx=(10, 0), pady=10)
    scrollbar.pack(side="right", fill="y", padx=(0, 10), pady=10)

    self.ver_resumen()

  def abrir_ventana_sin_pagar(self):
    winn = tk.Toplevel(self.root)
    winn.title("Empleados Sin Pagar - Tesorería")
    winn.geometry("1160x460")

    frame_top = tk.Frame(winn, padx=10, pady=8)
    frame_top.pack(fill="x")

    tk.Button(
        frame_top,
        text="Refrescar Lista",
        command=lambda: cargar_datos(),
    ).pack(side="left")

    columnas = (
        "id_planilla",
        "anio",
        "mes",
        "estado_planilla",
        "id_empleado",
        "ci",
        "empleado",
        "salario_base_mes",
        "bonos",
        "otros_descuentos",
        "neto_a_pagar",
    )

    encabezados = {
        "id_planilla": "ID PLANILLA",
        "anio": "AÑO",
        "mes": "MES",
        "estado_planilla": "ESTADO",
        "id_empleado": "ID EMP.",
        "ci": "CI",
        "empleado": "EMPLEADO",
        "salario_base_mes": "SALARIO BASE",
        "bonos": "BONOS",
        "otros_descuentos": "DESCUENTOS",
        "neto_a_pagar": "NETO A PAGAR",
    }

    tabla = ttk.Treeview(winn, columns=columnas, show="headings", height=16)
    for col in columnas:
      tabla.heading(col, text=encabezados[col])
      ancho = 160 if col == "empleado" else 95
      tabla.column(col, width=ancho, anchor="center")

    scroll_y = ttk.Scrollbar(winn, orient="vertical", command=tabla.yview)
    scroll_x = ttk.Scrollbar(winn, orient="horizontal", command=tabla.xview)
    tabla.configure(yscrollcommand=scroll_y.set, xscrollcommand=scroll_x.set)

    tabla.pack(side="left", fill="both", expand=True, padx=(10, 0), pady=(0, 10))
    scroll_y.pack(side="right", fill="y", padx=(0, 10), pady=(0, 10))
    scroll_x.pack(side="bottom", fill="x", padx=10)

    def cargar_datos():
      for fila in tabla.get_children():
        tabla.delete(fila)
      try:
        with conectar() as conn:
          with conn.cursor() as cur:
            cur.execute("SELECT * FROM tesoreria.empleados_sin_pagar;")
            for row in cur.fetchall():
              tabla.insert("", "end", values=row)
      except Exception as e:
        messagebox.showerror(
            "Error SQL", f"No se pudo cargar empleados_sin_pagar:\n{e}"
        )

    cargar_datos()

  def ver_resumen(self):
    for fila in self.tabla.get_children():
      self.tabla.delete(fila)
    try:
      with conectar() as conn:
        with conn.cursor() as cur:
          cur.execute("SELECT * FROM tesoreria.v_resumen_planilla_tesoreria;")
          for row in cur.fetchall():
            self.tabla.insert("", "end", values=row)
    except Exception as e:
      messagebox.showerror("Error SQL", f"No se pudo cargar la vista:\n{e}")

  def abrir_ventana_proveedores_sin_pagar(self):
    win = tk.Toplevel(self.root)
    win.title("Proveedores Sin Pagar - Tesorería")
    win.geometry("1120x460")

    frame_top = tk.Frame(win, padx=10, pady=8)
    frame_top.pack(fill="x")

    tk.Button(
        frame_top,
        text="Refrescar Lista",
        command=lambda: cargar_datos(),
    ).pack(side="left")

    columnas = (
        "id_proveedor",
        "nit",
        "proveedor",
        "estado_pago",
        "monto_pendiente",
    )

    encabezados = {
        "id_proveedor": "ID PROV.",
        "nit": "NIT",
        "proveedor": "PROVEEDOR",
        "estado_pago": "ESTADO",
        "monto_pendiente": "MONTO PENDIENTE",
    }

    tabla = ttk.Treeview(win, columns=columnas, show="headings", height=16)
    for col in columnas:
      tabla.heading(col, text=encabezados[col])
      if col == "proveedor":
        ancho = 260
      elif col == "nit":
        ancho = 150
      else:
        ancho = 120
      tabla.column(col, width=ancho, anchor="center")

    scroll_y = ttk.Scrollbar(win, orient="vertical", command=tabla.yview)
    scroll_x = ttk.Scrollbar(win, orient="horizontal", command=tabla.xview)
    tabla.configure(yscrollcommand=scroll_y.set, xscrollcommand=scroll_x.set)

    tabla.pack(side="left", fill="both", expand=True, padx=(10, 0), pady=(0, 10))
    scroll_y.pack(side="right", fill="y", padx=(0, 10), pady=(0, 10))
    scroll_x.pack(side="bottom", fill="x", padx=10)

    def cargar_datos():
      for fila in tabla.get_children():
        tabla.delete(fila)
      try:
        with conectar() as conn:
          with conn.cursor() as cur:
            cur.execute("SELECT * FROM tesoreria.proveedores_sin_pagar;")
            for row in cur.fetchall():
              tabla.insert("", "end", values=row)
      except Exception as e:
        messagebox.showerror(
            "Error SQL", f"No se pudo cargar proveedores_sin_pagar:\n{e}"
        )

    cargar_datos()

  # ==========================================
  # OPERACIÓN 1: REGISTRAR NÓMINA
  # ==========================================
  def abrir_ventana_nomina(self):
    win = tk.Toplevel(self.root)
    win.title("Registrar Nómina")
    win.geometry("400x280")
    win.grab_set()

    tk.Label(win, text="Mes (1-12):").pack(pady=(10, 2))
    entry_mes = tk.Entry(win)
    entry_mes.insert(0, "12")
    entry_mes.pack()

    tk.Label(win, text="Año (ej. 2026):").pack(pady=(6, 2))
    entry_anio = tk.Entry(win)
    entry_anio.insert(0, "2026")
    entry_anio.pack()

    tk.Label(
        win, text="CI o nombres empleados (vacío = todos los activos):"
    ).pack(pady=(6, 2))
    entry_filtros = tk.Entry(win, width=42)
    entry_filtros.insert(0, "")
    entry_filtros.pack()

    tk.Label(win, text="Salario base (ej. 3500.00):").pack(pady=(6, 2))
    entry_salario = tk.Entry(win)
    entry_salario.insert(0, "3500.00")
    entry_salario.pack()

    def guardar_nomina():
      try:
        mes = int(entry_mes.get().strip())
        anio = int(entry_anio.get().strip())
        filtros = [
            x.strip() for x in entry_filtros.get().split(",") if x.strip()
        ]
        salario = float(entry_salario.get().strip())

        with conectar() as conn:
          with conn.cursor() as cur:
            if filtros:
              cur.execute(
                  """
                                    SELECT id_empleado
                                    FROM tesoreria.empleado
                                    WHERE ci = ANY(%s) OR (primer_nombre || ' ' || apellido_paterno) ILIKE ANY(%s)
                                    """,
                  (filtros, [f"%{f}%" for f in filtros]),
              )
            else:
              cur.execute("SELECT id_empleado FROM tesoreria.empleado;")

            ids_empleados = [r[0] for r in cur.fetchall()]
            if not ids_empleados:
              conn.rollback()
              messagebox.showwarning(
                  "Aviso",
                  "No se encontraron empleados que coincidan con el filtro.",
              )
              return

            cur.execute(
                """
                                INSERT INTO tesoreria.planilla_sueldos (mes, anio, estado, fecha_generacion)
                                VALUES (%s, %s, 'BORRADOR', CURRENT_TIMESTAMP)
                                RETURNING id_planilla;
                                """,
                (mes, anio),
            )
            id_planilla = cur.fetchone()[0]

            cur.execute(
                """
                                INSERT INTO tesoreria.detalle_nomina (id_planilla, id_empleado, salario_base_mes, bonos, otros_descuentos)
                                SELECT %s, id_empleado, %s, 0.00, 0.00
                                FROM tesoreria.empleado
                                WHERE id_empleado = ANY(%s);
                                """,
                (id_planilla, salario, ids_empleados),
            )

            cur.execute(
                """
                                UPDATE tesoreria.planilla_sueldos
                                SET estado = 'APROBADA'
                                WHERE id_planilla = %s;
                                """,
                (id_planilla,),
            )
          conn.commit()

        messagebox.showinfo(
            "Éxito",
            f"Nómina {mes}/{anio} registrada y aprobada con"
            f" {len(ids_empleados)} empleado(s).",
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        messagebox.showerror("Error SQL", f"No se pudo registrar la nómina:\n{e}")

    tk.Button(win, text="Guardar y Aprobar", command=guardar_nomina).pack(
        pady=14
    )

  # ==========================================
  # OPERACIÓN 2: ACTUALIZAR SALDO CUENTA
  # ==========================================
  def abrir_ventana_saldo(self):
    win = tk.Toplevel(self.root)
    win.title("Actualizar Saldo de Cuenta Bancaria")
    win.geometry("380x210")
    win.grab_set()

    tk.Label(win, text="Número de cuenta bancaria empresa:").pack(pady=(12, 2))
    entry_cuenta = tk.Entry(win, width=30)
    entry_cuenta.insert(0, "4058192014")
    entry_cuenta.pack()

    tk.Label(win, text="Monto a sumar (ej. 1500.00):").pack(pady=(8, 2))
    entry_monto = tk.Entry(win, width=30)
    entry_monto.insert(0, "1500.00")
    entry_monto.pack()

    def guardar_saldo():
      try:
        num_cuenta = entry_cuenta.get().strip()
        monto = float(entry_monto.get().strip())

        if not num_cuenta:
          messagebox.showwarning("Aviso", "Ingresa el número de cuenta.")
          return

        with conectar() as conn:
          with conn.cursor() as cur:
            cur.execute(
                """
                                UPDATE tesoreria.cuenta_bancaria_empresa
                                SET saldo_actual = saldo_actual + %s
                                WHERE numero_cuenta = %s
                                RETURNING alias_cuenta, saldo_actual;
                                """,
                (monto, num_cuenta),
            )
            res = cur.fetchone()
          conn.commit()

        if res:
          messagebox.showinfo(
              "Éxito", f"Cuenta '{res[0]}' -> Nuevo saldo: {res[1]}"
          )
          win.destroy()
        else:
          messagebox.showwarning(
              "Aviso", "No se encontró una cuenta con ese número."
          )
      except Exception as e:
        messagebox.showerror("Error SQL", f"No se pudo actualizar el saldo:\n{e}")

    tk.Button(win, text="Actualizar Saldo", command=guardar_saldo).pack(pady=16)

  # ==========================================
  # OPERACIÓN 3: PAGAR EMPLEADOS CON GLOSA
  # ==========================================
  def abrir_ventana_pago(self):
    win = tk.Toplevel(self.root)
    win.title("Pago a empleados de una planilla")
    win.geometry("450x410")
    win.grab_set()

    tk.Label(win, text="ID de la nómina (planilla):").pack(pady=(10, 2))
    combo_planilla = ttk.Combobox(win, width=38, state="readonly")
    combo_planilla.pack()

    mapa_planillas = {}
    try:
      with conectar() as conn:
        with conn.cursor() as cur:
          cur.execute("""
              SELECT id_planilla, mes, anio, estado
              FROM tesoreria.planilla_sueldos
              ORDER BY id_planilla DESC;
              """)
          filas = cur.fetchall()
      opciones = []
      for id_p, mes_p, anio_p, estado_p in filas:
        texto = f"ID {id_p} ({mes_p}/{anio_p} - {estado_p})"
        opciones.append(texto)
        mapa_planillas[texto] = id_p

      combo_planilla["values"] = opciones
      if opciones:
        combo_planilla.current(0)
    except Exception as e:
      messagebox.showerror(
          "Error SQL", f"No se pudieron cargar los IDs de nómina:\n{e}"
      )

    tk.Label(win, text="Número de cuenta bancaria empresa:").pack(pady=(8, 2))
    entry_cuenta = tk.Entry(win, width=30)
    entry_cuenta.insert(0, "4058192014")
    entry_cuenta.pack()

    tk.Label(win, text="Monto por pago (ej. 3500.00):").pack(pady=(6, 2))
    entry_monto = tk.Entry(win)
    entry_monto.insert(0, "3500.00")
    entry_monto.pack()

    tk.Label(win, text="Números de comprobante (separados por coma):").pack(
        pady=(6, 2)
    )
    entry_comps = tk.Entry(win, width=44)
    entry_comps.insert(0, "COMP-NOM-001,COMP-NOM-002")
    entry_comps.pack()

    tk.Label(win, text="Glosa del movimiento:").pack(pady=(6, 2))
    entry_glosa = tk.Entry(win, width=44)
    entry_glosa.insert(0, "Pago de haberes de planilla")
    entry_glosa.pack()

    def guardar_pago():
      conn = None
      try:
        seleccion = combo_planilla.get().strip()
        if not seleccion or seleccion not in mapa_planillas:
          messagebox.showwarning("Aviso", "Selecciona un ID de nómina.")
          return

        id_planilla = mapa_planillas[seleccion]
        num_cuenta = entry_cuenta.get().strip()
        monto = float(entry_monto.get().strip())
        comprobantes = [
            c.strip() for c in entry_comps.get().split(",") if c.strip()
        ]
        glosa = entry_glosa.get().strip()

        if not num_cuenta:
          messagebox.showwarning("Aviso", "Ingresa el número de cuenta.")
          return
        if not comprobantes:
          messagebox.showwarning(
              "Aviso", "Ingresa al menos un número de comprobante."
          )
          return
        if not glosa:
          messagebox.showwarning("Aviso", "La glosa es obligatoria.")
          return
        if monto <= 0:
          messagebox.showwarning("Aviso", "El monto debe ser mayor a 0.")
          return

        conn = conectar()
        with conn:
          with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id_cuenta_bancaria_empresa
                FROM tesoreria.cuenta_bancaria_empresa
                WHERE numero_cuenta = %s;
                """,
                (num_cuenta,),
            )
            cta_row = cur.fetchone()
            if not cta_row:
              messagebox.showwarning(
                  "Aviso", "No existe una cuenta con ese número."
              )
              return
            id_cuenta = cta_row[0]

            cur.execute(
                """
                SELECT id_planilla, mes, anio
                FROM tesoreria.planilla_sueldos
                WHERE id_planilla = %s;
                """,
                (id_planilla,),
            )
            plan_row = cur.fetchone()
            if not plan_row:
              messagebox.showwarning(
                  "Aviso", f"No existe la nómina con ID {id_planilla}."
              )
              return
            _, mes_plan, anio_plan = plan_row

            registros = [
                (id_cuenta, "PAGO_NOMINA", monto, "EJECUTADO", comp, glosa)
                for comp in comprobantes
            ]

            cur.executemany(
                """
                INSERT INTO tesoreria.movimiento_tesoreria
                    (id_cuenta_bancaria_empresa, tipo_movimiento, monto, estado, numero_comprobante, glosa)
                VALUES (%s, %s, %s, %s, %s, %s);
                """,
                registros,
            )

            total_descontar = monto * len(registros)
            cur.execute(
                """
                UPDATE tesoreria.cuenta_bancaria_empresa
                SET saldo_actual = saldo_actual - %s
                WHERE id_cuenta_bancaria_empresa = %s
                RETURNING alias_cuenta, saldo_actual;
                """,
                (total_descontar, id_cuenta),
            )
            alias_cta, saldo_act = cur.fetchone()

            cur.execute(
                """
                UPDATE tesoreria.planilla_sueldos
                SET estado = 'PAGADA'
                WHERE id_planilla = %s;
                """,
                (id_planilla,),
            )

        messagebox.showinfo(
            "Éxito",
            f"Nómina ID {id_planilla} ({mes_plan}/{anio_plan}) pagada.\n"
            f"Se registraron {len(registros)} pago(s).\n"
            f"Cuenta '{alias_cta}' -> Saldo actual: {saldo_act}",
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        if conn is not None:
          try:
            conn.rollback()
          except Exception:
            pass
        messagebox.showerror("Error SQL", f"No se pudo registrar el pago:\n{e}")
      finally:
        if conn is not None:
          conn.close()

    tk.Button(win, text="Registrar Pagos", command=guardar_pago).pack(pady=14)

  # ==========================================
  # ACTUALIZAR NÓMINA EXISTENTE
  # ==========================================
  def abrir_ventana_nomina_actualizar(self):
    win = tk.Toplevel(self.root)
    win.title("Actualizar Nómina")
    win.geometry("420x360")
    win.grab_set()

    tk.Label(win, text="Mes de la planilla a actualizar (1-12):").pack(
        pady=(8, 2)
    )
    entry_mes = tk.Entry(win)
    entry_mes.insert(0, "12")
    entry_mes.pack()

    tk.Label(win, text="Año de la planilla (ej. 2026):").pack(pady=(6, 2))
    entry_anio = tk.Entry(win)
    entry_anio.insert(0, "2026")
    entry_anio.pack()

    tk.Label(
        win, text="CI o nombres empleados (vacío = todos en la planilla):"
    ).pack(pady=(6, 2))
    entry_filtros = tk.Entry(win, width=44)
    entry_filtros.insert(0, "")
    entry_filtros.pack()

    tk.Label(win, text="Nuevo salario base (ej. 3500.00):").pack(pady=(6, 2))
    entry_salario = tk.Entry(win)
    entry_salario.insert(0, "3500.00")
    entry_salario.pack()

    tk.Label(
        win, text="Estado de la nómina (BORRADOR / APROBADA / PAGADA):"
    ).pack(pady=(6, 2))
    entry_estado = tk.Entry(win)
    entry_estado.insert(0, "PAGADA")
    entry_estado.pack()

    def actualizar_nomina():
      try:
        mes = int(entry_mes.get().strip())
        anio = int(entry_anio.get().strip())
        filtros = [
            x.strip() for x in entry_filtros.get().split(",") if x.strip()
        ]
        salario = float(entry_salario.get().strip())
        estado = entry_estado.get().strip().upper()

        if not estado:
          messagebox.showwarning("Aviso", "Ingresa el estado de la nómina.")
          return

        with conectar() as conn:
          with conn.cursor() as cur:
            cur.execute(
                """
                                SELECT id_planilla
                                FROM tesoreria.planilla_sueldos
                                WHERE mes = %s AND anio = %s
                                ORDER BY id_planilla DESC
                                LIMIT 1;
                                """,
                (mes, anio),
            )
            plan_row = cur.fetchone()
            if not plan_row:
              conn.rollback()
              messagebox.showwarning(
                  "Aviso", f"No existe planilla para {mes}/{anio}."
              )
              return
            id_planilla = plan_row[0]

            cur.execute(
                """
                                UPDATE tesoreria.planilla_sueldos
                                SET estado = %s
                                WHERE id_planilla = %s;
                                """,
                (estado, id_planilla),
            )

            if filtros:
              cur.execute(
                  """
                                    UPDATE tesoreria.detalle_nomina dn
                                    SET salario_base_mes = %s
                                    FROM tesoreria.empleado e
                                    WHERE dn.id_empleado = e.id_empleado
                                      AND dn.id_planilla = %s
                                      AND (e.ci = ANY(%s) OR (e.primer_nombre || ' ' || e.apellido_paterno) ILIKE ANY(%s));
                                    """,
                  (
                      salario,
                      id_planilla,
                      filtros,
                      [f"%{f}%" for f in filtros],
                  ),
              )
            else:
              cur.execute(
                  """
                                    UPDATE tesoreria.detalle_nomina
                                    SET salario_base_mes = %s
                                    WHERE id_planilla = %s;
                                    """,
                  (salario, id_planilla),
              )

          conn.commit()

        messagebox.showinfo(
            "Éxito", f"Planilla de {mes}/{anio} actualizada a '{estado}'."
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        messagebox.showerror(
            "Error SQL", f"No se pudo actualizar la nómina:\n{e}"
        )

    tk.Button(win, text="Actualizar", command=actualizar_nomina).pack(pady=14)

  # ==========================================
  # PAGAR PROVEEDORES CON GLOSA
  # ==========================================
  def abrir_ventana_pago_proveedores(self):
    win = tk.Toplevel(self.root)
    win.title("Registrar Pago a Proveedores")
    win.geometry("420x320")
    win.grab_set()

    tk.Label(win, text="Número de cuenta bancaria empresa:").pack(pady=(10, 2))
    entry_cuenta = tk.Entry(win, width=30)
    entry_cuenta.insert(0, "4058192014")
    entry_cuenta.pack()

    tk.Label(win, text="Monto por pago (ej. 3500.00):").pack(pady=(6, 2))
    entry_monto = tk.Entry(win)
    entry_monto.insert(0, "3500.00")
    entry_monto.pack()

    tk.Label(win, text="Números de comprobante (separados por coma):").pack(
        pady=(6, 2)
    )
    entry_comps = tk.Entry(win, width=44)
    entry_comps.insert(0, "COMP-PROV-001,COMP-PROV-002")
    entry_comps.pack()

    tk.Label(win, text="Glosa del movimiento:").pack(pady=(6, 2))
    entry_glosa = tk.Entry(win, width=44)
    entry_glosa.insert(0, "Pago a proveedor")
    entry_glosa.pack()

    def guardar_pago():
      try:
        num_cuenta = entry_cuenta.get().strip()
        monto = float(entry_monto.get().strip())
        comprobantes = [
            c.strip() for c in entry_comps.get().split(",") if c.strip()
        ]
        glosa = entry_glosa.get().strip()

        if not num_cuenta:
          messagebox.showwarning("Aviso", "Ingresa el número de cuenta.")
          return
        if not comprobantes:
          messagebox.showwarning(
              "Aviso", "Ingresa al menos un número de comprobante."
          )
          return
        if not glosa:
          messagebox.showwarning("Aviso", "La glosa es obligatoria.")
          return

        with conectar() as conn:
          with conn.cursor() as cur:
            cur.execute(
                """
                                SELECT id_cuenta_bancaria_empresa
                                FROM tesoreria.cuenta_bancaria_empresa
                                WHERE numero_cuenta = %s;
                                """,
                (num_cuenta,),
            )
            cta_row = cur.fetchone()
            if not cta_row:
              conn.rollback()
              messagebox.showwarning(
                  "Aviso", "No existe una cuenta con ese número."
              )
              return
            id_cuenta = cta_row[0]

            registros = [
                (id_cuenta, "PAGO_PROVEEDOR", monto, "EJECUTADO", comp, glosa)
                for comp in comprobantes
            ]

            cur.executemany(
                """
                                INSERT INTO tesoreria.movimiento_tesoreria
                                    (id_cuenta_bancaria_empresa, tipo_movimiento, monto, estado, numero_comprobante, glosa)
                                VALUES (%s, %s, %s, %s, %s, %s);
                                """,
                registros,
            )
          conn.commit()

        messagebox.showinfo(
            "Éxito",
            f"Se registraron {len(registros)} pago(s) a proveedor.",
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        messagebox.showerror("Error SQL", f"No se pudo registrar el pago:\n{e}")

    tk.Button(win, text="Registrar Pagos", command=guardar_pago).pack(pady=14)

  # ==========================================
  # PAGAR A EMPLEADO EN ESPECÍFICO (SIN IDs)
  # ==========================================
  def abrir_ventana_empleado(self):
    win = tk.Toplevel(self.root)
    win.title("Pagar a Empleado en Específico")
    win.geometry("420x350")
    win.grab_set()

    tk.Label(win, text="CI o nombre del empleado:").pack(pady=(10, 2))
    entry_empleado = tk.Entry(win, width=36)
    entry_empleado.insert(0, "")
    entry_empleado.pack()

    tk.Label(win, text="Número de cuenta bancaria empresa:").pack(pady=(6, 2))
    entry_cuenta = tk.Entry(win, width=30)
    entry_cuenta.insert(0, "4058192014")
    entry_cuenta.pack()

    tk.Label(win, text="Monto a pagar (ej. 3500.00):").pack(pady=(6, 2))
    entry_monto = tk.Entry(win, width=30)
    entry_monto.insert(0, "3500.00")
    entry_monto.pack()

    tk.Label(win, text="Número de comprobante:").pack(pady=(6, 2))
    entry_comp = tk.Entry(win, width=36)
    entry_comp.insert(0, "COMP-EMP-001")
    entry_comp.pack()

    tk.Label(win, text="Glosa del movimiento:").pack(pady=(6, 2))
    entry_glosa = tk.Entry(win, width=44)
    entry_glosa.insert(0, "Pago individual a empleado")
    entry_glosa.pack()

    def guardar_pago_empleado():
      conn = None
      try:
        filtro_emp = entry_empleado.get().strip()
        num_cuenta = entry_cuenta.get().strip()
        monto_texto = entry_monto.get().strip()
        comprobante = entry_comp.get().strip()
        glosa = entry_glosa.get().strip()

        if not filtro_emp:
          messagebox.showwarning("Aviso", "Ingresa el CI o nombre del empleado.")
          return
        if not num_cuenta:
          messagebox.showwarning("Aviso", "Ingresa el número de cuenta.")
          return
        if not comprobante:
          messagebox.showwarning("Aviso", "Ingresa el número de comprobante.")
          return
        if not glosa:
          messagebox.showwarning("Aviso", "La glosa es obligatoria.")
          return

        try:
          monto = float(monto_texto)
        except ValueError:
          messagebox.showwarning("Aviso", "Ingresa un monto numérico válido.")
          return

        if monto <= 0:
          messagebox.showwarning("Aviso", "El monto debe ser mayor a 0.")
          return

        conn = conectar()
        with conn:
          with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id_empleado, primer_nombre || ' ' || apellido_paterno AS nombre_emp
                FROM tesoreria.empleado
                WHERE ci = %s
                   OR (primer_nombre || ' ' || apellido_paterno) ILIKE %s
                LIMIT 1;
                """,
                (filtro_emp, f"%{filtro_emp}%"),
            )
            emp_row = cur.fetchone()
            if not emp_row:
              messagebox.showwarning(
                  "Aviso", "No se encontró ningún empleado con ese CI o nombre."
              )
              return
            _, nombre_emp = emp_row

            cur.execute(
                """
                SELECT id_cuenta_bancaria_empresa
                FROM tesoreria.cuenta_bancaria_empresa
                WHERE numero_cuenta = %s;
                """,
                (num_cuenta,),
            )
            cta_row = cur.fetchone()
            if not cta_row:
              messagebox.showwarning(
                  "Aviso", "No existe una cuenta bancaria con ese número."
              )
              return
            id_cuenta = cta_row[0]

            glosa_completa = f"{glosa} - {nombre_emp}"
            cur.execute(
                """
                INSERT INTO tesoreria.movimiento_tesoreria
                    (id_cuenta_bancaria_empresa, tipo_movimiento, monto, estado, numero_comprobante, glosa)
                VALUES (%s, 'PAGO_NOMINA', %s, 'EJECUTADO', %s, %s);
                """,
                (id_cuenta, monto, comprobante, glosa_completa),
            )

            cur.execute(
                """
                UPDATE tesoreria.cuenta_bancaria_empresa
                SET saldo_actual = saldo_actual - %s
                WHERE id_cuenta_bancaria_empresa = %s
                RETURNING alias_cuenta, saldo_actual;
                """,
                (monto, id_cuenta),
            )
            cuenta_actualizada = cur.fetchone()

        alias_cta, saldo_act = cuenta_actualizada
        messagebox.showinfo(
            "Éxito",
            f"Pago registrado para {nombre_emp} (Comprobante: {comprobante}).\n"
            f"Cuenta '{alias_cta}' ({num_cuenta})\n"
            f"Saldo actual: {saldo_act}",
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        if conn is not None:
          try:
            conn.rollback()
          except Exception:
            pass
        messagebox.showerror("Error SQL", f"No se pudo registrar el pago:\n{e}")
      finally:
        if conn is not None:
          conn.close()

    tk.Button(win, text="Registrar Pago", command=guardar_pago_empleado).pack(
        pady=14
    )

  def abrir_ventana_proveedor_especifico(self):
    win = tk.Toplevel(self.root)
    win.title("Pagar a Proveedor en Específico")
    win.geometry("420x350")
    win.grab_set()

    tk.Label(win, text="NIT o nombre del proveedor:").pack(pady=(10, 2))
    entry_proveedor = tk.Entry(win, width=36)
    entry_proveedor.insert(0, "")
    entry_proveedor.pack()

    tk.Label(win, text="Número de cuenta bancaria empresa:").pack(pady=(6, 2))
    entry_cuenta = tk.Entry(win, width=30)
    entry_cuenta.insert(0, "4058192014")
    entry_cuenta.pack()

    tk.Label(win, text="Monto a pagar (ej. 3500.00):").pack(pady=(6, 2))
    entry_monto = tk.Entry(win, width=30)
    entry_monto.insert(0, "3500.00")
    entry_monto.pack()

    tk.Label(win, text="Número de comprobante:").pack(pady=(6, 2))
    entry_comp = tk.Entry(win, width=36)
    entry_comp.insert(0, "COMP-PROV-001")
    entry_comp.pack()

    tk.Label(win, text="Glosa del movimiento:").pack(pady=(6, 2))
    entry_glosa = tk.Entry(win, width=44)
    entry_glosa.insert(0, "Pago individual a proveedor")
    entry_glosa.pack()

    def guardar_pago_proveedor():
      conn = None
      try:
        filtro_prov = entry_proveedor.get().strip()
        num_cuenta = entry_cuenta.get().strip()
        monto_texto = entry_monto.get().strip()
        comprobante = entry_comp.get().strip()
        glosa = entry_glosa.get().strip()

        if not filtro_prov:
          messagebox.showwarning("Aviso", "Ingresa el NIT o nombre del proveedor.")
          return
        if not num_cuenta:
          messagebox.showwarning("Aviso", "Ingresa el número de cuenta.")
          return
        if not comprobante:
          messagebox.showwarning("Aviso", "Ingresa el número de comprobante.")
          return
        if not glosa:
          messagebox.showwarning("Aviso", "La glosa es obligatoria.")
          return

        try:
          monto = float(monto_texto)
        except ValueError:
          messagebox.showwarning("Aviso", "Ingresa un monto numérico válido.")
          return

        if monto <= 0:
          messagebox.showwarning("Aviso", "El monto debe ser mayor a 0.")
          return

        conn = conectar()
        with conn:
          with conn.cursor() as cur:
            # 1. Buscar proveedor sin pedir su ID
            cur.execute(
                """
                SELECT id_proveedor, razon_social
                FROM tesoreria.proveedor
                WHERE nit = %s
                   OR razon_social ILIKE %s
                LIMIT 1;
                """,
                (filtro_prov, f"%{filtro_prov}%"),
            )
            prov_row = cur.fetchone()
            if not prov_row:
              messagebox.showwarning(
                  "Aviso", "No se encontró ningún proveedor con ese NIT o nombre."
              )
              return
            _, nombre_prov = prov_row

            # 2. Buscar cuenta bancaria empresa por número de cuenta
            cur.execute(
                """
                SELECT id_cuenta_bancaria_empresa
                FROM tesoreria.cuenta_bancaria_empresa
                WHERE numero_cuenta = %s;
                """,
                (num_cuenta,),
            )
            cta_row = cur.fetchone()
            if not cta_row:
              messagebox.showwarning(
                  "Aviso", "No existe una cuenta bancaria con ese número."
              )
              return
            id_cuenta = cta_row[0]

            # 3. Registrar movimiento de pago a proveedor en tesorería
            glosa_completa = f"{glosa} - {nombre_prov}"
            cur.execute(
                """
                INSERT INTO tesoreria.movimiento_tesoreria
                    (id_cuenta_bancaria_empresa, tipo_movimiento, monto, estado, numero_comprobante, glosa)
                VALUES (%s, 'PAGO_PROVEEDOR', %s, 'EJECUTADO', %s, %s);
                """,
                (id_cuenta, monto, comprobante, glosa_completa),
            )

            # 4. Descontar automáticamente del saldo de la cuenta y obtener saldo actual
            cur.execute(
                """
                UPDATE tesoreria.cuenta_bancaria_empresa
                SET saldo_actual = saldo_actual - %s
                WHERE id_cuenta_bancaria_empresa = %s
                RETURNING alias_cuenta, saldo_actual;
                """,
                (monto, id_cuenta),
            )
            cuenta_actualizada = cur.fetchone()

        alias_cta, saldo_act = cuenta_actualizada
        messagebox.showinfo(
            "Éxito",
            f"Pago registrado para {nombre_prov} (Comprobante: {comprobante}).\n"
            f"Cuenta '{alias_cta}' ({num_cuenta})\n"
            f"Saldo actual: {saldo_act}",
        )
        win.destroy()
        self.ver_resumen()
      except Exception as e:
        if conn is not None:
          try:
            conn.rollback()
          except Exception:
            pass
        messagebox.showerror("Error SQL", f"No se pudo registrar el pago:\n{e}")
      finally:
        if conn is not None:
          conn.close()

    tk.Button(win, text="Registrar Pago", command=guardar_pago_proveedor).pack(
        pady=14
    )
    


if __name__ == "__main__":
  root = tk.Tk()
  app = AppTesoreria(root)
  root.mainloop()