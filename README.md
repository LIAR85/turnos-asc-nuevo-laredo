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
