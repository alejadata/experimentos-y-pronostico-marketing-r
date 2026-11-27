# 2. Análisis de la prueba A/B: reparto del tráfico, prueba clásica y visión bayesiana.

set.seed(123)

ab <- read.csv("datos/prueba_ab.csv", stringsAsFactors = FALSE)
t <- aggregate(cbind(visitas, conversiones) ~ variante, data = ab, FUN = sum)
t$tasa_pct <- round(100 * t$conversiones / t$visitas, 2)
print(t, row.names = FALSE)

# Primero: ¿el tráfico se repartió como se esperaba (50/50)?
p_reparto <- chisq.test(t$visitas, p = c(0.5, 0.5))$p.value
cat(sprintf("\nReparto del tráfico: p = %.3f -> %s\n", p_reparto,
            if (p_reparto < 0.001) "REVISAR, el reparto está desbalanceado" else "correcto"))

# Prueba de diferencia de proporciones (B - A)
prueba <- prop.test(rev(t$conversiones), rev(t$visitas), correct = FALSE)
tasa <- t$conversiones / t$visitas
cat(sprintf("Diferencia B - A: %.2f puntos (IC 95 %%: %.2f a %.2f)\n",
            100 * (tasa[2] - tasa[1]),
            100 * prueba$conf.int[1], 100 * prueba$conf.int[2]))
cat(sprintf("Mejora relativa: %.1f %% | valor p: %s\n",
            100 * (tasa[2] / tasa[1] - 1),
            format.pval(prueba$p.value, digits = 2, eps = 0.0001)))

# Visión bayesiana con una distribución previa uniforme Beta(1, 1)
n <- 200000
sim_a <- rbeta(n, 1 + t$conversiones[1], 1 + t$visitas[1] - t$conversiones[1])
sim_b <- rbeta(n, 1 + t$conversiones[2], 1 + t$visitas[2] - t$conversiones[2])
prob <- mean(sim_b > sim_a)
cat("Probabilidad de que B sea mejor que A:",
    if (prob > 0.999) "mayor que 99.9 %" else sprintf("%.1f %%", 100 * prob), "\n")

dir.create("salidas", showWarnings = FALSE)
write.csv(t, "salidas/02_analisis_ab.csv", row.names = FALSE)
