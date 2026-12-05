--% de pedidos con descuentos
SELECT
    ROUND(
        100.0 * COUNT(DISTINCT order_id) FILTER (WHERE discount > 0)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS p_pedidos_con_descuento
FROM northwind_olap.fact_sales;
/*
Pregunta: ¿Que porcentaje del total de los pedidos vendidos incluyen descuentos?
Grafico: Numero (KPI CARD) con formato de color condicional tipo semaforo en determinados rangos verde (0-35%), amarillo (35-55%) y rojo(55-100%).
Justificacion:
Elijo mostrar un numero porque el resultado es un solo indicador porcentual y un grafico de barras o torta agregarian ruido visual sin aportar muchas mas informacion. El codigo de colores le agragaria claridad para detectar el desempeño en un vistazo rapido, diciendonos si el uso de descuentos esta controlado (verde) o en nivel de alerta sobre el margen (rojo) (por si el numero no lo dice por si solo...)
*/