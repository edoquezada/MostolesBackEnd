use empresa_examen_practico_1;

-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 3
CREATE TABLE salario_del_empleado (
    id INT UNSIGNED,
    salario DOUBLE
);
ALTER TABLE salario_del_empleado
MODIFY id INT NOT NULL AUTO_INCREMENT PRIMARY KEY;

-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 4
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `function_p_4`(id int) 
RETURNS varchar(10) CHARSET utf8mb4
    READS SQL DATA
    DETERMINISTIC
BEGIN
    DECLARE v_presupuesto double;
    DECLARE v_promedio double;

    SELECT presupuesto INTO v_presupuesto -- Selecionamos presupuesto de cada id y lo guardamos en la variable
    FROM departamento
    WHERE id = departamento.id;

    SELECT AVG(presupuesto) INTO v_promedio -- Selecionamos el total presupuesto, hacemos la media y lo guardamos en la variable
    FROM departamento;

    IF v_presupuesto > v_promedio THEN -- Comparamos y generamos las salidas
        RETURN 'TRUE';
    ELSE
        RETURN 'FALSE';
    END IF;    
END$$
DELIMITER ;

SELECT `empresa_examen_practico_1`.`function_p_4`(1) `¿Superior a la media?`;

-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 5


