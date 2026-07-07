### EcoMarket - Base de Datos Relacional Completa (MySQL)

Este repositorio contiene la solución definitiva de base de datos para el ecosistema **EcoMarket**. El proyecto migra y normaliza un flujo de datos plano hacia un esquema relacional altamente optimizado bajo el motor **MySQL**, eliminando redundancias, asegurando la integridad referencial y exponiendo vistas analíticas listas para la toma de decisiones.

* * *

### 📌 Componentes del Script Consolidado

El script provisto agrupa el ciclo de vida estructural completo de la base de datos en tres fases consecutivas:

### 1\. Definición de Estructura (DDL)

Crea las 8 tablas del ecosistema aplicando un orden estricto de dependencias logísticas y restricciones avanzadas:

*   **`eco_city` y `eco_category`**: Catálogos maestros independientes (tablas base).
*   **`eco_distribution_center`, `eco_customer` y `eco_product`**: Entidades operativas que indexan llaves foráneas (`FK`) protegidas con políticas `ON DELETE RESTRICT`.
*   **`eco_order` y `eco_inventory`**: Control de transacciones y niveles de existencias físicas por centro de distribución.
*   **`eco_order_detail`**: Núcleo transaccional de alta concurrencia con validación de unicidad compuesta (`uk_order_product`).

### 2\. Consultas Analíticas Base (DML)

*   **Histórico de Ventas**: Un `INNER JOIN` masivo de 7 tablas que reconstruye el flujo cronológico de facturación, calculando el total por ítem en tiempo real.
*   **Estado de Inventarios**: Consulta logística diseñada para mapear de manera exacta qué productos están almacenados en cada centro de distribución física.

### 3\. Capa Analítica Avanzada (Views)

*   **`vista_reporte_excel`**: Una tabla virtual optimizada que emplea agregaciones matemáticas (`SUM()`) y agrupaciones (`GROUP BY`). Consolida registros duplicados, unifica criterios de texto y calcula el total financiero acumulado por cliente y producto, ordenando los resultados de mayor a menor impacto comercial.

* * *

### 📐 Arquitectura de Relaciones (Esquema Lógico)

text

      [ eco_category ] 
             │ (1)
             ▼ posee (1:N)
       [ eco_product ] ◄─────── almacena (N:M) ───────► [ eco_distribution_center ]
             │ (1)                       │                            ▲ (1)
             ▼                           ▼                            │
             │                    [ eco_inventory ]                   │ despacha (1:N)
             ▼ contiene (N:M)            * Cantidad                   │
       [ eco_order_detail ]                                           │
             ▲                                                        │
             │ (N)                                                    │
             ▼ pertenece (1:N)                                        │
       [ eco_order ] ◄───────────── realiza (1:N) ──────────── [ eco_customer ]
             ▲                                                        ▲
             │ (N)                                                    │ (N)
             └───────────── se ubica / pertenecen (1:N) --------------┴───► [ eco_city ]
    

Usa el código con precaución.

* * *

### 🚀 Guía de Uso e Implementación

### Requisitos Previos

*   Servidor MySQL 8.0 o superior instalado.
*   Cliente gráfico compatible (ej. **MySQL Workbench** o phpMyAdmin).

### Instrucciones de Ejecución

1.  Abra su gestor de bases de datos y conéctese al servidor.
2.  Abra una nueva pestaña de consultas SQL (*Query Tab*).
3.  Pegue el script consolidado completo.
4.  Presione el botón de ejecución (ícono del rayo en MySQL Workbench).
5.  Para consultar el reporte resumido unificado en cualquier momento, ejecute el siguiente comando simplificado:

sql

    SELECT * FROM bd_Luis_Mario_Suarez.vista_reporte_excel;
    ```
    

