/*
	Vamos a utilizar el SP "actualizar_columna_edad" (Ejercicio1_01-12-2026)"
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad_en_transaccion`()
BEGIN
	declare done int default false;
	declare a int unsigned;
    declare b date;
    
    declare cur1 cursor for select id, fecha_nacimiento from alumnos;
    
    declare continue handler for not found set done = true;
    -- nuevo handler
    declare exit handler for sqlexception, sqlwarning rollback;
    
    open cur1;
    
    repeat
		fetch cur1 into a, b;
        
        if not done then   
        -- inicia transaccion
        start transaction;
			update alumnos
            set edad = calcular_edad(b)
            where id = a;
		commit;
        
        end if;
    until done end repeat;
    
    close cur1;    
END$$
DELIMITER ;

table alumnos;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_lista_emails_alumnos`()
BEGIN
	SELECT GROUP_CONCAT(email SEPARATOR ', ') AS lista_emails
	FROM alumnos;
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad_en_transaccion`();

