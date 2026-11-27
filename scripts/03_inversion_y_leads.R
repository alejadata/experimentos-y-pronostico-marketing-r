# 3. Qué relación hay entre inversión y leads: lineal o con rendimientos decrecientes.
source("scripts/00_modelo.R")

d <- leer_inversion()

# Se ajusta con las primeras 88 semanas y se evalúa con las 16 más recientes.
entrena <- d[1:88, ]
prueba <- d[89:104, ]

evaluar <- function(formula, nombre) {
  m <- lm(formula, data = entrena)
  e <- prueba$leads - predict(m, prueba)
  data.frame(modelo = nombre, aic = round(AIC(m), 1),
             r2_ajustado = round(summary(m)$adj.r.squared, 3),
             error_medio_prueba = round(mean(abs(e)), 1),
             error_pct_prueba = round(100 * mean(abs(e) / prueba$leads), 1))
}

comparacion <- rbind(evaluar(formula_lineal, "lineal"),
                     evaluar(formula_log, "logaritmico"))
print(comparacion, row.names = FALSE)

m <- lm(formula_log, data = d)
cat("\nModelo logarítmico con todas las semanas\n")
print(round(coef(summary(m)), 4))

b <- coef(m)[[2]]  # coeficiente del logaritmo de la inversión
cat(sprintf("\nEn temporada normal, duplicar la inversión se asocia con %.0f leads semanales más.\n",
            b * log(2)))

dir.create("salidas", showWarnings = FALSE)
png("salidas/03_inversion_y_leads.png", width = 1000, height = 620, res = 120)
par(mar = c(4, 4, 3, 1))
colores <- c(normal = "grey40", alta = "#FF4E1B", baja = "grey75")
plot(d$inversion_usd, d$leads, pch = 16, col = colores[as.character(d$temporada)],
     xlab = "Inversión semanal (USD)", ylab = "Leads", main = "Inversión y leads por semana")
x <- seq(min(d$inversion_usd), max(d$inversion_usd), length.out = 200)
for (t in levels(d$temporada)) {
  nuevo <- data.frame(inversion_usd = x, temporada = factor(t, levels = levels(d$temporada)))
  lines(x, predict(m, nuevo), col = colores[t], lwd = 2)
}
legend("topleft", paste("Temporada", names(colores)), col = colores, pch = 16, bty = "n")
invisible(dev.off())

png("salidas/03_diagnostico_residuos.png", width = 1000, height = 500, res = 120)
par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
plot(fitted(m), resid(m), pch = 16, col = "grey35", xlab = "Valores ajustados",
     ylab = "Residuos", main = "Residuos vs. ajustados")
abline(h = 0, lty = 2)
qqnorm(resid(m), pch = 16, col = "grey35", main = "Normalidad de los residuos")
qqline(resid(m))
invisible(dev.off())

cat(sprintf("Prueba de normalidad de residuos (Shapiro-Wilk): p = %.3f\n",
            shapiro.test(resid(m))$p.value))

write.csv(comparacion, "salidas/03_comparacion_modelos.csv", row.names = FALSE)
