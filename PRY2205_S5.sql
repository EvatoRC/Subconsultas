-- ============================================================================================================================= --
--                                                              CASOS
-- ============================================================================================================================= --

--   Caso 1 : Listado de Clientes   --

SELECT
       TO_CHAR(numrun,'999G999G999') || '-' || dvrun AS "RUT Cliente",
       INITCAP(pnombre || ' ' || appaterno) AS "Nombre Cliente",
       UPPER(p.nombre_prof_ofic) AS "Profesión Cliente",
       TO_CHAR(fecha_inscripcion, 'DD-MM-YYYY') AS "Fecha de Inscripción",
       direccion AS "Dirección Cliente"
FROM cliente c
JOIN profesion_oficio p 
     ON c.cod_prof_ofic = p.cod_prof_ofic
WHERE EXTRACT(YEAR FROM fecha_inscripcion) >
      (SELECT ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
         FROM cliente)
  AND UPPER(p.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
  AND cod_tipo_cliente = 10          
ORDER BY numrun;    

--   Caso 2 : Aumento de crédito   --

DROP TABLE CLIENTES_CUPOS_COMPRA;

CREATE TABLE CLIENTES_CUPOS_COMPRA AS
SELECT
    c.numrun || '-' || c.dvrun AS rut_cliente,
    ROUND(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS edad,
    TO_CHAR(tc.cupo_disp_compra, '$999G999G999') AS cupo_disponible_compra,
    UPPER(tcli.nombre_tipo_cliente) AS tipo_cliente
FROM cliente c
JOIN tarjeta_cliente tc
    ON c.numrun = tc.numrun
JOIN tipo_cliente tcli
    ON c.cod_tipo_cliente = tcli.cod_tipo_cliente
WHERE tc.cupo_disp_compra >= (
        SELECT MAX(tc2.cupo_disp_compra)
        FROM tarjeta_cliente tc2
        WHERE EXTRACT(YEAR FROM tc2.fecha_solic_tarjeta) =
              EXTRACT(YEAR FROM SYSDATE) - 1
      )
ORDER BY edad ASC;

SELECT * FROM CLIENTES_CUPOS_COMPRA;