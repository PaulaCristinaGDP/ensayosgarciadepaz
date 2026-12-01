---

editor_options: 
  markdown: 
    wrap: 72
---

# ensayosgarciadepaz

<!-- badges: start -->

<!-- badges: end -->

**ensayosgarciadepaz** es un paquete de R que se conecta de forma remota a la base de datos [AACT](https://aact.ctti-clinicaltrials.org/) (Aggregate Analysis of ClinicalTrials.gov) mediante SQL sobre PostgreSQL, sin necesidad de descargar archivos. Permite resumir los ensayos clínicos registrados por fase clínica para una patología y conocer los promotores con más ensayos en Fase 3.

## Instalación

Puedes instalar la versión de desarrollo desde [GitHub](https://github.com/PaulaCristinaGDP/ensayosgarciadepaz) con:

``` r
# install.packages("remotes")
remotes::install_github("PaulaCristinaGDP/ensayosgarciadepaz")
```

El paquete depende de `DBI` y `RPostgres`, que se instalan automáticamente.

## Configuración de las credenciales de AACT

Para consultar AACT necesitas una cuenta gratuita. Las credenciales **nunca** se escriben en el código: se guardan en el archivo `.Renviron`, que está fuera del repositorio.

1.  Regístrate en <https://aact.ctti-clinicaltrials.org/> y anota tu usuario y contraseña.

2.  Abre tu archivo `.Renviron` desde la consola de R:

    ``` r
    usethis::edit_r_environ()
    ```

3.  Añade estas dos líneas con tus datos reales, deja una línea en blanco al final y guarda:

    ```         
    AACT_USER=tu_usuario_aact
    AACT_PASSWORD=tu_password_aact
    ```

4.  Reinicia R (*Session → Restart R* o `Ctrl/Cmd + Shift + F10`) y comprueba que se leen:

    ``` r
    Sys.getenv("AACT_USER")
    ```

Si las variables no están definidas, `resumen_ensayos_aact()` se detiene con el mensaje *"Configura AACT_USER y AACT_PASSWORD en tu archivo .Renviron."*

## Tablas de AACT que consulta el paquete

Todas las consultas se hacen sobre el esquema `ctgov` del servidor `aact-db.ctti-clinicaltrials.org` (puerto 5432, base de datos `aact`).

| Tabla | Campos utilizados | Función que la usa |
|------------------------|------------------------|------------------------|
| `ctgov.studies` | `nct_id`, `phase`, `enrollment`, `overall_status` | `resumen_ensayos_aact()`, `resumen_promotores_fase3()` |
| `ctgov.conditions` | `nct_id`, `name` | `resumen_ensayos_aact()` |
| `ctgov.sponsors` | `nct_id`, `name`, `lead_or_collaborator` | `resumen_promotores_fase3()` |

Las tablas se cruzan mediante el identificador del ensayo, `nct_id`.

## Funciones

- **`resumen_ensayos_aact(patologia)`**: busca la patología en `conditions` (búsqueda parcial, sin distinguir mayúsculas) y devuelve, por fase clínica, el número de ensayos (`num_ensayos`) y el reclutamiento medio (`reclutamiento_medio`).
- **`resumen_promotores_fase3(limite)`**: devuelve los promotores principales (*lead*) con más ensayos en Fase 3, desglosados por estado de reclutamiento.

## Ejemplo

``` r
library(ensayosgarciadepaz)

# Ensayos por fase clínica sobre melanoma
resumen_ensayos_aact("Melanoma")

# Los 10 promotores con más ensayos en Fase 3
resumen_promotores_fase3(limite = 10)

# Ayuda de las funciones
?resumen_ensayos_aact
?resumen_promotores_fase3
```
