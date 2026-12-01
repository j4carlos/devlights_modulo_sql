-- % de envios entregados a tiempo
SELECT
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE shipped_date <= required_date)
        / NULLIF(COUNT(*) FILTER (WHERE shipped_date IS NOT NULL), 0),
        2
    ) AS p_envios_a_tiempo
FROM public.orders;

/*
Pregunta: ¿Que porcentaje del total de ordenes enviadas llego dentro del plazo comprometido con el cliente?
El grafico es Numero (KPI CARD) con formato de color condicional tipo semaforo en determinados rangos, rojo(0-50), amarillo (50-75) y verde (75-100)
Justificacion:
Elijo mostrar un numero porque el resultado es un solo indicador porcentual y con el codigo de colores le agragaria claridad para detectar el desempeño en un vistazo rapido (por si el numero no lo dice por si solo...)
*/