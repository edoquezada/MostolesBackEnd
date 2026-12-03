drop database if exists transacciones;
create database transacciones;
use transacciones;

drop table if exists t1;
create table t1 (id int not null primary key, nombre varchar(45) not null);

-- Crear SP "ejemplo_de_transaccion"
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_de_transaccion`()
BEGIN
	-- start transaction;
    insert into t1 values (1, "Eliso"), (2, "Elias"), (3, "Julian"), (4, "Belen");
    update t1 set nombre = "Ariel" where id = 3;
    update t1 set id = 1 where id = 2;
    -- commit;
END$$
DELIMITER ;

CALL `transacciones`.`ejemplo_de_transaccion`();

-- Dentro de una transacción
truncate table t1;

CALL `transacciones`.`ejemplo_de_transaccion`(@result);
select @result;


table t1;
SELECT 
    CASE @result
        WHEN -1 THEN 'No se ha podido ejecutar el SP'
        WHEN 0 THEN 'Todo OK'
    END as `Resultado de la ejecucion del SP`; 


/* Cuando el procedimiento almacenado ya devuelve un mensaje */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_de_transactions_2`(out result varchar(45))
BEGIN
	declare exit handler for sqlexception 
    begin
		set result = "Fallo y Rollback";
        rollback;
    end;
    
    set result = "Todo correcto";

	start transaction;
	insert into t1 values (1, "Eliso"), (2, "Elias"), (3, "Julian"), (4, "Belen");
    update t1 set nombre = "Ariel" where id = 3;
    update t1 set id = 1 where id = 2;
	commit;
END$$
DELIMITER ;

set @resultado2 = "";
CALL `transacciones`.`ejemplo_de_transactions_2`(@resultado2);
select @resultado2;

-- Y comprobamos que la tabla t1 esta vacia
table t1;


