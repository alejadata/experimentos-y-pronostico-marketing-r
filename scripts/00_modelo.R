# Datos y fórmula compartidos por los scripts 03 y 04.

leer_inversion <- function(ruta = "datos/inversion_leads_semanal.csv") {
  d <- read.csv(ruta, stringsAsFactors = FALSE)
  d$semana <- as.Date(d$semana)
  mes <- as.integer(format(d$semana, "%m"))
  d$temporada <- factor(ifelse(mes %in% c(1, 11), "alta",
                        ifelse(mes == 12, "baja", "normal")),
                        levels = c("normal", "alta", "baja"))
  d
}

# Rendimientos decrecientes: cada duplicación de la inversión suma una cantidad
# parecida de leads, y la temporada cambia tanto el nivel como esa cantidad.
# Dividir entre 1000 hace que los efectos de temporada se lean a 1000 USD.
formula_log <- leads ~ log(inversion_usd / 1000) * temporada
formula_lineal <- leads ~ inversion_usd * temporada
