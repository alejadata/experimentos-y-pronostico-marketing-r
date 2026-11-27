# Genera datos SIMULADOS de una prueba A/B y de inversión semanal con sus leads.
# No corresponden a ningún negocio real. Semilla fija: siempre da los mismos archivos.
# Ejecutar desde la raíz del repositorio:  Rscript datos/generar_datos.R

set.seed(2026)

# Prueba A/B: dos versiones de una página de aterrizaje durante 35 días
dias <- seq(as.Date("2026-09-07"), by = "day", length.out = 35)
ab <- expand.grid(variante = c("A", "B"), fecha = dias, stringsAsFactors = FALSE)
visitas_dia <- rep(rpois(length(dias), 520), each = 2)
ab$visitas <- rbinom(nrow(ab), visitas_dia, 0.5)
ab$conversiones <- rbinom(nrow(ab), ab$visitas, ifelse(ab$variante == "A", 0.050, 0.062))
write.csv(ab[, c("fecha", "variante", "visitas", "conversiones")],
          "datos/prueba_ab.csv", row.names = FALSE)

# Dos años de inversión semanal y leads, con rendimientos decrecientes
semanas <- seq(as.Date("2024-11-04"), by = "week", length.out = 104)
inversion <- round(runif(104, 300, 2500), 2)
mes <- as.integer(format(semanas, "%m"))
temporada <- ifelse(mes %in% c(1, 11), 1.20, ifelse(mes == 12, 0.80, 1))
esperados <- (-330 + 68 * log(inversion)) * temporada
leads <- rpois(104, esperados * rlnorm(104, 0, 0.08))
write.csv(data.frame(semana = semanas, inversion_usd = inversion, leads = leads),
          "datos/inversion_leads_semanal.csv", row.names = FALSE)

cat("Listo:", nrow(ab), "filas de la prueba A/B y", length(semanas), "semanas.\n")
