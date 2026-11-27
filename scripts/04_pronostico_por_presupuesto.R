# 4. Cuántos leads esperar según el presupuesto de la próxima semana.
source("scripts/00_modelo.R")

presupuestos <- c(500, 1000, 1500, 2000, 4000)  # USD por semana
temporada <- "normal"                           # "normal", "alta" o "baja"

d <- leer_inversion()
m <- lm(formula_log, data = d)

nuevo <- data.frame(inversion_usd = presupuestos,
                    temporada = factor(temporada, levels = levels(d$temporada)))
pred <- predict(m, nuevo, interval = "prediction", level = 0.80)

tabla <- data.frame(presupuesto_usd = presupuestos,
                    leads_esperados = round(pred[, "fit"]),
                    minimo_80 = round(pmax(pred[, "lwr"], 0)),
                    maximo_80 = round(pred[, "upr"]),
                    costo_por_lead_usd = round(presupuestos / pred[, "fit"], 2))

# Costo de cada lead ADICIONAL al subir de un presupuesto al siguiente
tabla$costo_lead_adicional <- round(c(NA, diff(presupuestos) / diff(pred[, "fit"])), 2)

rango <- range(d$inversion_usd)
tabla$fuera_de_rango <- presupuestos < rango[1] | presupuestos > rango[2]

cat("Temporada:", temporada, "| Intervalo de predicción del 80 %\n\n")
print(tabla, row.names = FALSE)
cat(sprintf("\nInversión observada: %.0f a %.0f USD. Fuera de ese rango es extrapolación.\n",
            rango[1], rango[2]))

dir.create("salidas", showWarnings = FALSE)
write.csv(tabla, "salidas/04_pronostico_por_presupuesto.csv", row.names = FALSE, na = "")
