# Turnos ASC Nuevo Laredo

Aplicación web inicial para programar turnos semanales y preparar una exportación CSV para Recursos Humanos.

## Funciones actuales
- Alta, cambio de rol y baja de colaboradores (analistas/supervisores).
- Programación semanal por colaborador con siglas de turnos.
- Navegación entre semanas y filtro por puesto.
- Guardado local automático en el navegador mediante `localStorage`.
- Exportación CSV con columnas: `Colaborador,Puesto,Fecha,Siglas`.
- Importación básica de personal por CSV con columnas `nombre,puesto`.
- Indicadores de colaboradores, asignaciones incompletas y aviso preliminar de múltiples supervisores en turno 2.

## Catálogo inicial (validar con RH)
| Siglas | Referencia | Horario |
|---|---|---|
| ASC_S_1_NVL | Apertura | 06:30–15:30 |
| ASC_S_2_NVL | Turno 2 / Consulado | 07:00–16:00 |
| ASC_S_3_NVL | Cierre | 08:00–17:00 |
| ASC_SAT_NLD | Sábado | 07:00–14:00 |
| TRA_NLD | Capacitación | Por confirmar |

Las siglas se incluyeron como base inicial de trabajo; deben cotejarse con la hoja `turnosSemanales` del Excel oficial. **No se han configurado aún códigos confirmados para vacaciones, descanso, festivos u otras incidencias.** El turno 2 no indica necesariamente que un colaborador está físicamente asignado al Consulado. Por ello, la advertencia de Consulado es solo orientativa.

## Ejecutar
Abrir `index.html` directamente en un navegador moderno. No se requiere instalación ni servidor.

## Publicación web
Puede publicarse mediante GitHub Pages desde la rama `main` y la carpeta raíz, si la configuración del repositorio lo permite. Publicar en GitHub **no equivale** a desplegar la app en una URL.

## Privacidad y seguridad
- El repositorio debe ser **privado** antes de incorporar listados reales de trabajadores o datos internos.
- El repositorio contiene solo código y catálogo genérico.
- Los nombres y turnos capturados se guardan en el navegador local, no se suben a GitHub ni a un servidor.
- El almacenamiento local no permite sincronización entre equipos ni control de acceso; **no usar como sistema institucional de producción**.
- Exportar y respaldar el CSV antes de borrar datos del navegador.

## Próximas fases
1. Confirmar todas las siglas y el formato exacto de importación de RH desde el archivo oficial.
2. Reglas configurables de rotación de supervisores y asignación de analistas.
3. Calendario mensual, sábados, feriados, permisos, vacaciones y validaciones.
4. Importación/exportación fiel del Excel oficial (XLS/XLSX).
5. Autenticación, base de datos privada, control de permisos y auditoría de cambios.


## Guardar, recuperar e importar roles (versión 2)
1. Elige una fecha de referencia y el tipo de rol **Semanal** o **Mensual**.
2. Captura las asignaciones en la tabla. Para un rol mensual puedes cambiar de semana dentro del mes; la opción **Guardar rol actual** captura las asignaciones de todo el mes indicado.
3. Escribe un nombre para identificar la versión y presiona **Guardar rol actual**. Se añade a **Mis roles guardados**.
4. Utiliza **Abrir** para recuperar una programación. Tras confirmar, se sustituyen únicamente las asignaciones dentro de ese período; otras semanas o meses se conservan.
5. Utiliza **Descargar JSON** para respaldar un rol, o **Respaldar todos (JSON)** para respaldar la colección.
6. **Cargar roles (JSON o CSV)** recupera roles previamente descargados en JSON, o importa filas de un CSV con `Colaborador,Puesto,Fecha,Siglas` para guardarlas como un nuevo rol.
7. La exportación CSV para RH ahora sigue el selector de período (semanal o mensual).

**Almacenamiento:** los roles guardados persisten solamente en el `localStorage` del navegador actual. No se sincronizan en otros dispositivos; exporta respaldos JSON. El CSV de RH no contiene metadatos de versiones guardadas. En importación CSV, las siglas desconocidas se omiten y se muestra el número de registros rechazados. Los archivos Excel `.xls/.xlsx` originales no se admiten aún como importación directa de roles.

**Precaución:** esta versión sigue siendo un prototipo sin autenticación ni almacenamiento institucional. Antes de cargar información personal real, implementar una base de datos privada y permisos por usuario.

## Supabase: configuración obligatoria
**Proyecto conectado en código:** `https://cvndxncrxewkooglownu.supabase.co`.

1. En Supabase, abre **SQL Editor → New query**.
2. Copia y ejecuta el contenido completo de [supabase/setup.sql](supabase/setup.sql). Hasta hacerlo, el guardado remoto dará error de tabla inexistente.
3. En **Authentication → Providers → Email**, comprueba que el acceso con correo y contraseña esté habilitado. Puede requerir confirmación por correo.
4. Abre la aplicación (sitio HTTPS recomendado). En **Respaldo en Supabase**, crea una cuenta o inicia sesión.
5. Si hay datos en la nube, decide si recuperarlos o conservar la copia local. **Subir datos locales** reemplaza el respaldo remoto tras confirmación.
6. Guarda un rol semanal o mensual. El guardado automático sincroniza el estado del espacio de trabajo (colaboradores, horarios y roles guardados).
7. Para otro equipo, inicia sesión con la misma cuenta y recupera el respaldo remoto.

La clave `sb_publishable_...` del navegador es una clave **pública** diseñada para clientes y no una clave de servidor. Nunca subas a GitHub la contraseña de la base de datos, `service_role` o `sb_secret_...`. Las políticas RLS de `supabase/setup.sql` restringen cada fila a su usuario autenticado.

**Limitaciones actuales:** no hay resolución automática de conflictos simultáneos entre dispositivos: prevalece el último guardado. Si necesitas recuperación histórica, descarga un JSON con tus roles. No se ha ejecutado el SQL en el proyecto Supabase desde este chat y no se ha realizado aún una prueba de inicio de sesión extremo a extremo.

## Panel nacional (10 oficinas)
Nuevo acceso sin correo ni registro visible: Tijuana, Ciudad Juárez, Nogales, Nuevo Laredo, Matamoros, Monterrey, Guadalajara, Hermosillo, Mérida y CDMX.

**PASOS OBLIGATORIOS PARA ACTIVAR**:
1. Supabase → SQL Editor: ejecutar [supabase/national-offices.sql](supabase/national-offices.sql), luego del setup previo.
2. Supabase → Authentication → Providers → habilitar **Anonymous Sign-Ins**. Es autenticación interna de Supabase, sin registro por correo para el usuario.
3. Abrir la web actualizada y seleccionar una oficina.
4. **Nuevo Laredo (NLD)** tiene contraseña inicial `admin123`, únicamente si antes no se configuró otra. Las nueve oficinas restantes quedan bloqueadas hasta que el administrador les asigne una contraseña en SQL.
5. Para establecer una contraseña diferente a cualquier oficina, en SQL Editor ejecutar:
   ```sql
   update public.asc_offices
   set password_hash = extensions.crypt('CAMBIA_POR_UNA_CLAVE_FUERTE', extensions.gen_salt('bf',10))
   where code = 'TIJ';
   ```
   Cambiar `TIJ` por el código de la oficina (CJS, NOG, NLD, MAM, MTY, GDL, HMO, MID, MEX). No insertar secretos en GitHub.

**Separación de oficinas:** cada oficina guarda un único documento JSON con sus colaboradores, horarios y roles en `asc_office_data`. La función `asc_enter_office` valida la contraseña en PostgreSQL y asigna la oficina a una sesión anónima de Supabase. Las políticas RLS solo dan acceso a la fila asociada a esa sesión. Los respaldos locales se separan por código de oficina. No hay traslado automático de información del diseño anterior por usuario: si existían datos anteriores, exportarlos e importarlos tras verificar la oficina de destino.

**Seguridad:** `admin123` es una contraseña débil de ejemplo, NO adecuada para el acceso nacional o para datos reales. Cambiarla por una contraseña exclusiva fuerte antes de operar con empleados, y agregar protección ante intentos repetidos. La sesión anónima de Supabase no sustituye la identidad personal de un administrador. Las ediciones simultáneas de una oficina pueden sobrescribirse, ya que prevalece el último guardado. Aún no se ha ejecutado este SQL ni validado el flujo extremo a extremo desde esta conversación.

## Restauración del diseño original ASC Planner PRO v3 (2 dic 2026)
La pantalla de roles fue reemplazada por el diseño recuperado del archivo original `ASC_Planner_PRO_Mensual_v3.html`, del proyecto “Marcar colaboradores en amarillo”. Incluye:
- Calendario mensual, cinco bloques semanales, asignación de apertura/cierre/Consulado, cuatro analistas, personal fijo y alternancia de sábados.
- Excepciones F, ADMIN, H2 y edición directa de siglas.
- Exportación XLSX/CSV y descarga/importación de respaldos JSON.
- Versiones guardadas semanales y mensuales desde **Mis roles guardados**.
- Portada nacional con diez oficinas y acceso por contraseña verificada en Supabase.

**Protección de datos:** el repositorio público no incluye los nombres reales, IDs ni horarios históricos que estaban incrustados en el HTML original. Para Nuevo Laredo, el administrador debe importar su respaldo privado JSON desde el botón **Importar respaldo** después de iniciar sesión. Las otras oficinas deben importar su propio roster. La plantilla contiene solo colaboradores ficticios de demostración.

**Supabase:** usa las tablas y funciones de `supabase/repair-office-access.sql` y la corrección de RLS `supabase/fix-office-session-permissions.sql`. La nueva interfaz guarda su estado en el campo `payload.planner` de `asc_office_data`; el payload anterior de cada oficina se conserva como `payload.legacy` cuando se migra, en lugar de descartarlo. Se recomienda exportar los datos previos antes de migrar. La sincronización todavía usa último guardado prevalece en ediciones simultáneas.

**Estado de pruebas:** se verificó la sintaxis JavaScript del archivo en GitHub. No se ha verificado el inicio de sesión ni el guardado extremo a extremo en el navegador contra Supabase. Requiere que el SQL de permisos esté ejecutado.

## Generación mensual: H2s, Admin Days y cobertura por área
Al pulsar **Generar mes**, antes de generar se abre una ventana para capturar los días de **H2s en Operación** y **Admin Days**, ambos opcionales (números de día separados por coma). Se conservan los festivos configurados y se usan las fechas para determinar el rol.

Cada semana requiere:
- **Consulado:** 1 supervisor rotativo y 4 analistas (greeters). En H2: 07:00–16:00.
- **Pick and Pack:** Vanessa como supervisora fija, un analista titular y un analista buffer. En H2: 07:00–16:00.
- **Operación:** en H2 todos entran 07:00–16:00, salvo **un supervisor rotativo (turno de cierre) y un analista de Operación** que trabajan 08:00–17:00. Se exige una cobertura mínima de **7 analistas en Operación**, excluyendo los cuatro greeters de Consulado, el titular y el buffer de Pick and Pack.
- Los tres supervisores operativos continúan en rotación y Vanessa permanece fija.
- **Admin Days sin H2:** se mantiene la regla previa de Consulado 08:00–17:00. Si coinciden H2 y Admin Day, H2 tiene prioridad y Consulado permanece 07:00–16:00.
- Las siglas usadas son `ASC_S_2_NVL` para 07:00–16:00 y `ASC_S_3_NVL` para 08:00–17:00. No se crean siglas nuevas.
- El calendario sigue permitiendo ajustes individuales; comprobarlos antes de exportar porque los cambios posteriores pueden alterar la cobertura.

El generador bloquea la generación si no existen los cuatro greeters, las dos posiciones de Pick and Pack, el analista de cierre H2 o el mínimo de siete analistas disponibles en Operación. Si el mes no contiene H2, el analista de cierre H2 puede quedar sin asignar. Los nombres reales del personal deben importarse mediante respaldo privado: nunca se suben al repositorio público.

## Actualización: dotación flexible y descansos de sábado
- **Sin H2:** Operación y Pick and Pack trabajan de **08:00 a 17:00**. Consulado conserva 07:00–16:00, salvo su excepción de Admin Day.
- **Con H2:** Operación y Pick and Pack trabajan 07:00–16:00, excepto un supervisor y un analista de Operación que cubren **08:00 a 17:00**. Consulado mantiene 1 supervisor y sus greeters de 07:00 a 16:00.
- **Dotación flexible:** cuatro greeters, titular y buffer, y siete analistas en Operación son referencias habituales, no cantidades rígidas. El editor permite dejar espacios sin asignar y muestra advertencias de cobertura. **El cierre H2 sí requiere supervisor y analista**.
- **Sábados:** el panel independiente `Sábados: selecciona quién trabaja y quién descansa` muestra cada sábado del mes, casillas por colaborador, conteos y botones para todos activos/descansando. Trabaja = `ASC_SAT_NLD`, descanso = `ADMIN`. Los ajustes son independientes por fecha y se conservan al generar el mes; la alternancia automática queda como acción opcional. Personal protegido no puede editarse.
- La funcionalidad fue comprobada a nivel de sintaxis JavaScript. Pendiente validar operación completa en navegador y Supabase.
