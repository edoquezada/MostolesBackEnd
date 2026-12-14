use empresa_examen_practico_1;


-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 3
CREATE TABLE salario_del_empleado (
    id INT UNSIGNED PRIMARY KEY,
    salario DOUBLE,
    CONSTRAINT fk_salario_empleado 
        FOREIGN KEY (id) REFERENCES empleado(id)
        ON DELETE CASCADE -- Si elimino un empleado esta sentencia borra su salario correspondiente en esta tabla
        ON UPDATE CASCADE -- Si cambio un id de empleado este reasigna automaticmanete en esta tabla
);


-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 4
-- FUNCION PREGUNTA 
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
-- FUNCION PREGUNTA 5
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `function_p_5`(id int) RETURNS double
    READS SQL DATA
    DETERMINISTIC
BEGIN
	declare v_presupuesto double;
    
    select presupuesto into v_presupuesto -- Buscamos el valor del presupuesto segun el id y lo asignamos a la variable
    from departamento
    where id = departamento.id;

RETURN v_presupuesto;
END$$
DELIMITER ;

select `empresa_examen_practico_1`.`function_p_5`(3) `Presupuesto Asignado`;


-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 6
-- SP PREGUNTA 6
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `sp_p_6`()
BEGIN
	declare v_id_emp int unsigned; -- variables para asignar los id de las tablas
    declare v_id_dpto int unsigned;
    
    declare v_prsto double; -- variables para guardar los datos de las funciones
    declare v_avg varchar(10);
    declare v_salario double;
    
    declare done boolean default false; -- variable para el handler not found
    
    declare cur_exam cursor for -- delcaramos el cursor asignandole la consulta que va a recorrer
    select id, id_departamento 
    from empleado;
    
    declare exit handler for not found set done = true; -- si no encuetra mas filas done pasa a true y sale del cursor
    
    declare exit handler for sqlexception -- manejador de errores, si algo va mal devuelve todo a su estado original
    begin
		rollback;
    end;
    
    start transaction; -- Transicion no solictada en el enunciado pero la pongo por buenas practicas
    
    open cur_exam; -- se abre el cursor
    
    ejercicio6: loop
		fetch cur_exam into v_id_emp, v_id_dpto; -- leemos la fila del cursor y guardamos los datos en las variables
        
        if done then -- si no quedan filas sale del bucle
			leave ejercicio6;
		end if;
        
        if v_id_dpto is null then -- empleado sin dpto asignado (null) le asignamos 1000, posiblemente becario
			set v_salario = 1000;
		else
			set v_prsto = function_p_5(v_id_dpto); -- llamo a las funciones de las preguntas 4 y 5 y las asigno a las variables 
            set v_avg = function_p_4(v_id_dpto);     
				-- se compreuban las condiciones
				if v_prsto = 0 or v_prsto is null then -- Si el presupuesto es 0
					set v_salario = 1000;
				elseif v_avg = "TRUE" then -- Si el presupuesto es mayor a la media
					set v_salario = v_prsto * 0.10;
				else -- Si el presupuesto es mayor a 0 pero menor a la media
					set v_salario = v_prsto * 0.05;            
				end if;
		end if;
        
        insert into salario_del_empleado (id, salario) -- guadamos los valores en la tabla slarios del empleado
        values (v_id_emp, v_salario);
    
    end loop ejercicio6;
    
    close cur_exam; -- cerramos el cursor
    
    commit;  -- si todo ha ido bien se guardan los cambios

END$$
DELIMITER ;

CALL `empresa_examen_practico_1`.`sp_p_6`();






