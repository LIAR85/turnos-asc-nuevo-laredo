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
