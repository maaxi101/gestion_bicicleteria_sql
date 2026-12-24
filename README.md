# Gestión de Bicicletería

Diseño de una base de datos en SQL Server para una cadena de bicicleterías: migración desde una única tabla sin normalizar a un modelo relacional y, a partir de ese modelo, un esquema de inteligencia de negocios.

Trabajo práctico de Base de Datos (UTN FRBA, 2C 2026), aprobado. La materia lo plantea como grupal; el diseño, la migración, el modelo BI y la documentación los hice yo.

## En números

| | |
|---|---|
| Tabla de origen | 291.899 filas y 89 columnas, con ventas, alquileres, reparaciones y compras mezclados |
| Modelo relacional | 29 tablas, 29 stored procedures de carga, 35 índices y 1 trigger |
| Modelo BI | 7 dimensiones, 6 tablas de hechos y 11 vistas de negocio |
| Migración completa | 2 a 3 minutos, sin cursores |

## Modelo relacional

![Diagrama entidad-relación](docs/der.png)

## Modelo de inteligencia de negocios

![Diagrama del modelo BI](docs/der-bi.png)

## Decisiones que vale la pena mirar

- **Ninguna restricción sin comprobarla.** Antes de declarar una clave o un `CHECK` conté cuántas filas la rompían. Así aparecieron 126 DNI con más de un nombre: el cliente se identifica por DNI, nombre y apellido.
- **Los datos no se corrigen.** Documenté 11 inconsistencias del origen, con su cantidad de casos y cómo las trata el modelo.
- **Migración todo o nada.** Un procedure principal llama a los demás dentro de una transacción con `TRY/CATCH`. Al final comparé la cantidad de filas de cada tabla con el origen.
- **Trigger contra alquileres superpuestos.** Impide que una bicicleta se alquile a dos clientes a la vez. Se crea después de migrar, porque el origen ya traía casos así.
- **Promedios que dan bien.** Las tablas de hechos guardan solo sumas y conteos. Los promedios y porcentajes se calculan en las vistas, para no promediar promedios.
- **Función de tabla inline** para calcular el rango etario a la fecha de cada operación, que SQL Server resuelve dentro de la consulta y no fila por fila.

## Archivos

| Archivo | Contenido |
|---|---|
| [`sql/script_creacion_inicial.sql`](sql/script_creacion_inicial.sql) | Modelo relacional, índices, migración y trigger |
| [`sql/script_creacion_BI.sql`](sql/script_creacion_BI.sql) | Dimensiones, hechos, carga y vistas |

Los scripts se ejecutan en ese orden sobre SQL Server 2022. Necesitan la tabla de origen, que es de la cátedra y no está incluida en el repo.
