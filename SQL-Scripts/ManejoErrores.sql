/*
	

	DECLARE handler_action HANDLER
		FOR condition_value [, condition_value] ...
		statement

	handler_action: {
		CONTINUE
	  | EXIT
	  | UNDO
	}

	condition_value: {
		mysql_error_code
	  | SQLSTATE [VALUE] sqlstate_value
	  | condition_name
	  | SQLWARNING
	  | NOT FOUND
	  | SQLEXCEPTION
	}
*/

/*
	Ejemplo 1. declare continue handler
    Maneja el error (1022) o la condición (SQLSTATE '23000') que se genera cuando se intenta insertar un registro en una tabla
    que generaria una clave (key) duplicada
*/

-- Paso #1
drop database if exists test2;
create database test2;
use test2;

-- Paso #2
create table test2.t (s1 int, primary key (s1));

-- Paso #3
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handler_demo`()
BEGIN
	declare continue handler for sqlstate '23000' set @x = 1;
    
    set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (2);
    set @x = 3;
    
END$$
DELIMITER ;

CALL `test2`.`handler_demo`();
select @x;

/*
	Ejercicio #1
    modificar el SP 'handler_demo' para manejar una condicion llamada "registro duplicado"
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handler_demo_ejercicio1`()
BEGIN
	declare `registro_duplicado` condition for sqlstate '23000';
	declare continue handler for `registro_duplicado` set @x = 1;
    
    set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (2);
    set @x = 3;
END$$
DELIMITER ;

CALL `test2`.`handler_demo_ejercicio1`();
select @x;


/*
	Eliminar los registros de la table t, previamente
*/

truncate table test2.t;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handler_demo_exit`()
BEGIN
	declare `registro_duplicado` condition for sqlstate '23000';
	declare exit handler for `registro_duplicado` set @x = 1;
    
    set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (2);
    set @x = 3;
END$$
DELIMITER ;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handlerdemo_exit`()
BEGIN
	DECLARE REGISTRO_DUPLICADO CONDITION for sqlstate '23000';
	declare exit handler for REGISTRO_DUPLICADO set @x = 10;
    
    set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
  
END$$
DELIMITER ;

CALL `test2`.`handler_demo_exit`();
select @x;

/* Ejercicio # 2 

	Modificar el SP anterior, para salir y no hacer absolutamente nada, es decir, no ejecutar
    ninguna sentencia de SQL;
    
    Mostrar el valor de la variable de sesion @x
*/

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handlerdemo_exit_ejercicio_2`()
BEGIN
	DECLARE REGISTRO_DUPLICADO CONDITION for sqlstate '23000';
	declare exit handler for REGISTRO_DUPLICADO begin end;
    
    set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
  
END$$
DELIMITER ;













