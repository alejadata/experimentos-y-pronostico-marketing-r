# Experimentos y pronóstico en marketing con R

Dos preguntas frecuentes en pauta, respondidas con estadística: **¿la versión nueva de verdad convierte más?** y **¿cuántos leads puedo esperar con este presupuesto?**

Los scripts usan solo R base, sin paquetes adicionales.

## Los datos

> **Importante:** los datos son **simulados**. No corresponden a ningún negocio real. Los genera `datos/generar_datos.R` con semilla fija. Los valores no son referencias del mercado.

| Archivo | Qué contiene |
|---|---|
| `datos/prueba_ab.csv` | 35 días de una prueba de dos páginas de aterrizaje: `fecha`, `variante`, `visitas`, `conversiones` |
| `datos/inversion_leads_semanal.csv` | 104 semanas: `semana`, `inversion_usd`, `leads` |

## Cómo usarlo

Desde la carpeta del repositorio (en RStudio: `Session > Set Working Directory`):

```bash
Rscript scripts/01_tamano_de_muestra.R
Rscript scripts/02_analisis_ab.R
Rscript scripts/03_inversion_y_leads.R
Rscript scripts/04_pronostico_por_presupuesto.R
```

Las tablas y los gráficos quedan en `salidas/`.

| Script | Qué responde |
|---|---|
| `00_modelo.R` | Lectura de datos y fórmula del modelo, compartidas por 03 y 04 |
| `01_tamano_de_muestra.R` | ¿Cuántas visitas y días necesita la prueba? |
| `02_analisis_ab.R` | ¿Se repartió bien el tráfico? ¿Gana B? ¿Por cuánto? |
| `03_inversion_y_leads.R` | ¿La relación entre inversión y leads es lineal o se satura? |
| `04_pronostico_por_presupuesto.R` | ¿Cuántos leads esperar y cuánto cuesta cada lead adicional? |

## Resultados de referencia

**Prueba A/B**

- Para detectar una mejora relativa del 20 % sobre una tasa del 5 % hacen falta **8.158 visitas por versión** (33 días con 500 visitas diarias).
- A convierte **5,03 %** y B **6,69 %**. Diferencia: **1,66 puntos** (IC 95 %: 0,98 a 2,34).
- La mejora observada es del **33 %**, aunque los datos se simularon con tasas de 5,0 % y 6,2 % (24 %). Una sola prueba puede exagerar o quedarse corta: mira el intervalo, no solo el número central.

**Inversión y leads**

- El modelo logarítmico supera al lineal: AIC **744,0** frente a 769,9 y error en las 16 semanas de prueba de **9,9 %** frente a 13,1 %.
- En temporada normal, duplicar la inversión se asocia con unos **48 leads semanales más**.
- Pasar de 1.000 a 1.500 USD suma leads a unos **17,67 USD** cada uno, más del doble del costo promedio a 1.000 USD (7,09 USD).

![Inversión y leads por semana](salidas/03_inversion_y_leads.png)

## Cómo leer los resultados

- El modelo muestra una **asociación**, no demuestra que la inversión cause esos leads. Para afirmarlo hace falta un experimento.
- Cualquier presupuesto fuera del rango observado (349 a 2.473 USD) es extrapolación y el script lo marca.
- La temporada alta (enero y noviembre) y la baja (diciembre) son supuestos de este ejemplo. Define las de tu negocio en `00_modelo.R`.
- No detengas una prueba A/B apenas parezca haber un ganador: fija la duración antes de empezar.

## In English

R scripts (base R only) for marketing experiments and forecasting: sample size, A/B test analysis (frequentist and Bayesian), diminishing-returns modelling and lead forecasts by budget. All data is simulated.

## Autoría

Material de Alejandra González. Más sobre mi trabajo en analítica de datos: [alejadata.pro](https://alejadata.pro/). Licencia [MIT](LICENSE).
