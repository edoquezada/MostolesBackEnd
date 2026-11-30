/*
	SENTENCIAS COMPUESTAS
    Url de Documentación: https://dev.mysql.com/doc/refman/9.7/en/sql-compound-statements.html
    
    A compound statement is a block that can contain other blocks; declarations for variables, 
    condition handlers, and cursors; and flow control constructs such as loops and conditional tests.
*/

/*
	Estructuras de control (Flow Control Constructs).
    Sentencias para el control de flujo de ejecución de un Script 
    (Conjunto de sentencias de SQL que tienen relacion entre ellas)
    
    1. Sentecias Condicionales: que como su nombre indica, evaluan una condición, es decir,
    una expresion que tiene como resultadio un valor booleano (TRUE, FALSE), para que la ejecucióinsertdel script
    continue por una via u otra.
		- IF-THEN-ELSE
        IF search_condition THEN statement_list
			[ELSEIF search_condition THEN statement_list] ...
			[ELSE statement_list]
		END IF
	
    A modo de ejemplo vamos a crear la función: SimpleCompare, que esta en la docu oficial.
    https://dev.mysql.com/doc/refman/9.7/en/if.html
    
    Como la funcion no utiliza sentencias SQL, mejor crear una BBDD aparte:
*/

drop database if exists test;
create database test;
use test;

DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `SimpleCompare`(n int, m int) RETURNS varchar(20) CHARSET utf8mb4
    NO SQL
BEGIN
	declare s varchar(20);
    
    if n > m 
		then set s = '>';
    elseif n = m
		then set s = '=';
	else
		set s = '<';
    end if;
    
    set s = concat(n, ' ', s, ' ', m);
RETURN s;
END$$
DELIMITER ;

/*
	LLAMADA A LA FUNCIÓN
*/

select `test`.`SimpleCompare`(10, 5);

/*
	CASE: alternativa a IF-THEN-ELSE para cuando hay que evaluar muchas condiciones
*/

/*Definir el siguiente SP que muestra un mensaje en relacion con el dia de la semana
que se recibe como parametro */

set @dia = "Viernes";
CALL `test`.`case_example`(@dia, @result);
select @result;

/* 
EJERCICIO # 1 del Viernes 27 de Noviembre.

Crear una funcion que reciba como parametro un fecha y le extraiga el dia de la semana
y muestre un mensaje en dependencia del dia de la semana en cuestion, es decir, muy 
similar al SP case_example
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejercicio1`(in fecha varchar(20), out diaSemana varchar(100))
BEGIN
	declare dia varchar(50) default " ";
    declare idioma_actual varchar(20);
    SET idioma_actual = (select @@lc_time_names);
    set @@lc_time_names = 'es_ES';
    set dia = DAYNAME(fecha);
    case dia
		when "Lunes" then set diaSemana = "Hoy es Lunes";
        when "Martes" then set diaSemana = "Hoy es Martes";
        when "Miercoles" then set diaSemana = "Hoy es Miercoles";
        when "Jueves" then set diaSemana = "Hoy es Juernes, los nuevos viernes";
        when "Viernes" then set diaSemana = "Hoy es Viernes y el cuerpo lo sabe";
        else set diaSemana = "Es fin de semana, si?";
	end case;
    set @@lc_time_names = idioma_actual;
END$$
DELIMITER ;


set @fecha = '2026-11-27';
CALL ejercicio1(@fecha, @mensaje);
SELECT @mensaje;


SELECT ejercicio1('2026-11-27');

DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `ejercicio1`(fecha VARCHAR(20)) RETURNS varchar(100) CHARSET utf8mb4
    DETERMINISTIC
BEGIN
    DECLARE dia VARCHAR(50) DEFAULT " ";
    DECLARE idioma_actual VARCHAR(20);
    DECLARE diaSemana VARCHAR(100);

    SET idioma_actual = (SELECT @@lc_time_names);
    SET @@lc_time_names = 'es_ES';
    SET dia = DAYNAME(fecha);

    CASE dia
        WHEN "Lunes" THEN SET diaSemana = "Hoy es Lunes";
        WHEN "Martes" THEN SET diaSemana = "Hoy es Martes";
        WHEN "Miercoles" THEN SET diaSemana = "Hoy es Miercoles";
        WHEN "Jueves" THEN SET diaSemana = "Hoy es Juernes, los nuevos viernes";
        WHEN "Viernes" THEN SET diaSemana = "Hoy es Viernes y el cuerpo lo sabe";
        ELSE SET diaSemana = "Es fin de semana, si?";
    END CASE;

    SET @@lc_time_names = idioma_actual;

    RETURN diaSemana;
END$$
DELIMITER ;

/* Sentencias/Intrucciones Repetitivas o bucles. Estas sentencias, como su nombre indica, posibilitan
ejecutar un grupo de sentencias mientras se cumpla, o hasta que se cumpla una condicion determinada, 
o se deje de cumplir 

1- LOOP
2- REPEAT
3- WHILE */

/* LOOP

Sintaxis: 

[begin_label:] LOOP
    statement_list
END LOOP [end_label]

A modo de ejemplo: 

Crear un SP que incremente el valor de un parametro de entrada hasta que se 
alcance el valor de 10 */

use test;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `doiterate`(p1 int)
BEGIN
	label1: loop
		set p1 = p1 + 1;
        if p1 < 10 then
			iterate label1;
		end if;
        leave label1;
    end loop label1;
    set @xxx = p1;
END$$
DELIMITER ;

set @p11 = 2;
CALL `test`.`doiterate`(@p11);

select @xxx;

/*
	OTRO EJEMPLO DE LOOP
    Crear un SP que incremente el valo de un contador hasta que se alcance un valor tope que tambien se recibe como parametro.
    La suma acumulada sera un parametro de salida del SP
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_loop`(in tope int, out suma int)
BEGIN
	declare contador int default 0;
    
    set contador = 1;
    set suma = 0;
    
    bucle: loop
		if contador > tope then
			leave bucle;
		end if;
        -- concepto acumulador
        set suma = suma + contador;
        set contador = contador +1;
    end loop bucle;

END$$
DELIMITER ;

/*
	Sentencia bucle REPEAT
*/

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_repeat`(in tope int, out suma int)
BEGIN
	declare contador int;

	set contador = 1;
	set suma = 0;

	repeat
	set suma = suma + contador;
	set contador = contador + 1;
	until contador > tope
	end repeat;

END$$
DELIMITER ;

set @tope = 10;

CALL `test`.`ejemplo_bucle_repeat`(@tope, @suma);
select @suma;


/*
	Sentencia WHILE
    Sintaxis:
    [begin_label:] WHILE search_condition DO
    statement_list
	END WHILE [end_label]
    A modo de ejemplo el mismo SP:
*/

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_while`(in tope int, out suma int)
BEGIN
	declare contador int;
    set contador = 1;
    set suma = 0;
    
    while contador <= tope do
		set suma = suma + contador;
        set contador = contador + 1;
    end while;
END$$
DELIMITER ;

CALL `test`.`ejemplo_bucle_while`(@tope, @suma);
select @suma;




















