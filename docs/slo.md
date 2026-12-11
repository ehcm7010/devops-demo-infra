# SLOs de demo-app

| SLI | Objetivo | Ventana |
|---|---|---|
| Disponibilidad (peticiones sin 5xx) | 99,5 % o más | 30 días |
| Latencia p95 | menos de 300 ms | 5 min |
| Tasa de error (5xx) | menos de 1 % | 5 min |

Las reglas están en observability/app-slo-rules.yaml.
Presupuesto de error de disponibilidad: 0,5 % de las peticiones, unos 3,6 horas al mes.
