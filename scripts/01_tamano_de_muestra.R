# 1. Cuántas visitas hacen falta ANTES de lanzar una prueba A/B.

tasa_actual <- 0.05              # tasa de conversión de la versión actual
mejoras <- c(0.10, 0.20, 0.30)   # mejora relativa mínima que interesa detectar
visitas_por_dia <- 500           # visitas diarias, sumando las dos versiones
alfa <- 0.05                     # riesgo de declarar un ganador que no existe
potencia <- 0.80                 # probabilidad de detectar la mejora si existe

tabla <- do.call(rbind, lapply(mejoras, function(m) {
  n <- ceiling(power.prop.test(p1 = tasa_actual, p2 = tasa_actual * (1 + m),
                               sig.level = alfa, power = potencia)$n)
  data.frame(mejora_relativa_pct = 100 * m,
             tasa_objetivo_pct = round(100 * tasa_actual * (1 + m), 2),
             visitas_por_version = n,
             dias_necesarios = ceiling(2 * n / visitas_por_dia))
}))

print(tabla, row.names = FALSE)
cat("\nRecomendación: fijar la duración antes de empezar y completar semanas enteras.\n")

dir.create("salidas", showWarnings = FALSE)
write.csv(tabla, "salidas/01_tamano_de_muestra.csv", row.names = FALSE)
