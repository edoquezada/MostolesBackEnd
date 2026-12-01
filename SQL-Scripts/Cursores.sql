/*
	CURSORES:
    Los cursores nos permiten almacenar un conjunto de resgistros de una o varias tablas relacionadas
    en una estructura que podemos ir recorriendo de forma secuencial, es decir, gistro a registro ir realizando 
    operaciones diferentes en dependencia del cumplimiento de determinadas condiciones
    
    Propiedades:
    - Asensitive: el servidor puede o no realizar una copia de la trabla resultante.
    - Read Only: Son de solo lectura y no permite actualizar los datos o registros.
    - NonScrollable: Solamente pueden ser recorridos en una doreccion y no podemos saltarnos filas, por lo general son FORWARD ONLY
    
    Operaciones con los cursores:
    - Declarar el cursor DECLARE. El primer paso que tenemos que hacer paera trabajar con un cursor es declararlo,
    la sintaxis oara declarar un cursor es la siguiente:
		
        DECLARE cursor_name CURSOR FOR SELECT_STATEMENT;
        
        -- Una vez declarado hay que abrirlo
        OPEN cursor_name
        
        -- FETCH: Una vez que el cursosr esta abierto podemos ir obteniendo cada una de las filas con FETCH,
        la sintaxis es la siguiente:
        FETCH [[NEXT] FROM] cursor_name INTO var_name [, var_name]...
        
        Cuando se esta recorriendo un cursor y no quedan mas registros por recorrer se lanza el error
        NOT FOUND que se corresponde con el valor SQLSTATE '02000'. por lo cual cuando estemos 
        trabajando con cursores es necesario declarar un handler para manejar este error.
        La sintaxis seria la siguiente:
        
			DECLARE CONTINUE HANDLER FOR NOT FOUND ...;
            
		-- CLOSE. Cuando hemos terminado de trabajar con el cursor tenemos que cerrarlo        
*/

/*
	Nuestro primer cursor:
    Va a ir leyendo registros de dos tablas y va a ir insertando en una tercera tabla en dependencia del cumplimiento de
    determinadas condiciones.
    El SP del cursor le llamaremos cursordemo1
*/

-- Paso 1
drop database if exists test_cursores;
create database test_cursores;
use test_cursores;

-- Paso 2
create table t1 (
	id int unsigned primary key,
    data varchar(16)
);
create table t2 (
	i int unsigned
);
create table t3 (
	data varchar(16),
    i int unsigned
);

insert into t1 values (1, 'A');
insert into t1 values (2, 'B');
insert into t2 values (10);
insert into t2 values (20);

-- Paso 3. Crear SP
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursordemo1`()
BEGIN
	declare done int default false;
	declare a char(16);
    declare b, c int;
    
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    
    -- El handler siguiente es para controlar que hacer cuando se llegue al final de los cursores
    -- que se genera la condicion de error NOT FOUND
    -- Observar que el handler va a continuacion de la decvlaracion de los cursores
    
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    read_loop: loop
		fetch cur1 into b, a;
        fetch cur2 into c;
        
        -- Comprobar si hemos llegado o no al final de algun cursor
        -- donde se generaria la condicion NOT FOUND
        if done then 
			leave read_loop;
        end if;
        
        if b < c then
			insert into test_cursores.t3 values (a, b);
		else 
			insert into test_cursores.t3 values (a, c);
        end if;        
    end loop read_loop;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

CALL `test_cursores`.`cursordemo1`();
table t3;

/*
	El mismo SP pero utilizando el bucle W
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursordemo2`()
BEGIN
	declare done int default false;
	declare a char(16);
    declare b, c int;
    
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    
    -- El handler siguiente es para controlar que hacer cuando se llegue al final de los cursores
    -- que se genera la condicion de error NOT FOUND
    -- Observar que el handler va a continuacion de la decvlaracion de los cursores
    
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    while done = false do
		fetch cur1 into b, a;
        fetch cur2 into c;
        
        -- Comprobar si hemos llegado o no al final de algun cursor
        -- donde se generaria la condicion NOT FOUND
        if not done then        
			if b < c then
				insert into test_cursores.t3 values (a, b);
			else 
				insert into test_cursores.t3 values (a, c);
			end if;         
        end if;
    end while;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

truncate table t3;

CALL `test_cursores`.`cursordemo2`();

/*
	Ejercicio 1. Martes 1 diciembre:
    Crear SP cursordemo3 a partir de los anteriores pero utilizando el bucle REPEAT UNTIL
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursordemo3`()
BEGIN
	declare done int default false;
	declare a char(16);
    declare b, c int;
    
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    
    -- El handler siguiente es para controlar que hacer cuando se llegue al final de los cursores
    -- que se genera la condicion de error NOT FOUND
    -- Observar que el handler va a continuacion de la decvlaracion de los cursores
    
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    repeat
		fetch cur1 into b, a;
        fetch cur2 into c;
        
        -- Comprobar si hemos llegado o no al final de algun cursor
        -- donde se generaria la condicion NOT FOUND
        if not done then        
			if b < c then
				insert into test_cursores.t3 values (a, b);
			else 
				insert into test_cursores.t3 values (a, c);
			end if;         
        end if;
    until done
    end repeat;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

CALL `test_cursores`.`cursordemo3`();










