#' Resumen de ensayos clinicos en Fase 3 por promotor y estado
#'
#' Consulta la base de datos remota AACT cruzando las tablas \code{ctgov.studies}
#' y \code{ctgov.sponsors} para identificar los promotores principales con mayor
#' numero de ensayos clinicos en Fase 3 segun su estado de reclutamiento.
#'
#' @param limite Numero entero que indica cuantos registros maximos devolver
#'   ordenados de mayor a menor frecuencia (por defecto, \code{15}).
#'
#' @return Un \code{data.frame} con las columnas \code{promotor},
#'   \code{estado_reclutamiento} y \code{total_ensayos}.
#' @export
#'
#' @importFrom DBI dbConnect dbDisconnect dbGetQuery
#' @importFrom RPostgres Postgres
#' @examples
#' \dontrun{
#' resultados <- resumen_promotores_fase3(limite = 10)
#' head(resultados)
#' }
resumen_promotores_fase3 <- function(limite = 15) {
  if (!is.numeric(limite) || limite <= 0) {
    stop("El parametro 'limite' debe ser un numero positivo.")
  }

  con <- DBI::dbConnect(
    RPostgres::Postgres(),
    dbname = "aact",
    host = "aact-db.ctti-clinicaltrials.org",
    port = 5432,
    user = Sys.getenv("AACT_USER"),
    password = Sys.getenv("AACT_PASSWORD")
  )
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  query <- sprintf(
    "SELECT
       sp.name AS promotor,
       s.overall_status AS estado_reclutamiento,
       COUNT(DISTINCT s.nct_id) AS total_ensayos
     FROM ctgov.studies s
     INNER JOIN ctgov.sponsors sp
       ON s.nct_id = sp.nct_id
     WHERE s.phase = 'PHASE3'
       AND sp.lead_or_collaborator = 'lead'
     GROUP BY sp.name, s.overall_status
     ORDER BY total_ensayos DESC
     LIMIT %d;",
    as.integer(limite)
  )

  DBI::dbGetQuery(con, query)
}
