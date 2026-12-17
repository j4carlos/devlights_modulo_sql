# Módulo SQL y visualización — Devlights Bootcamp 5.0 | Data & Cloud

Repositorio con los ejercicios prácticos, consultas, scripts y entregas correspondientes al módulo de **Data & cloud** la parte de **SQL y visualizaciones** del bootcamp de Data de **Devlights**.

## Entorno de Trabajo (Docker)

La mayoría de los ejercicios y pruebas se desarrollaron y ejecutaron sobre un entorno local contenedorizado con **Docker**, compuesto por los siguientes servicios:

- **PostgreSQL:** Motor de base de datos relacional donde se aloja el esquema de práctica y se ejecutan los scripts SQL/PL/pgSQL.
- **pgAdmin:** Interfaz web de administración para ejecutar consultas, inspeccionar objetos (tablas, vistas, índices, triggers) y analizar planes de ejecución (`EXPLAIN ANALYZE`).
- **Metabase:** Herramienta de BI y visualización conectada a PostgreSQL para explorar datos y construir consultas/métricas a partir de las tablas y vistas del modelo.
