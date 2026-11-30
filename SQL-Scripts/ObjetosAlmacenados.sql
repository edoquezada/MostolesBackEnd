/*
Objetos Almacenados:
cada vez que se va aejecutar una consulta entra en accion un componente del RDBMS (Sistema de gestión de BBDD) 
denominado analizador u optimizador de consulta, que estudia el plan de ejecucion de la consulta, es decir, lo que
tiene que hacer para devolvernos lo que se pide, unas veces con solo ir al indice sera suficiente,
otras habra que unir tablas pero, en cualquier caso, es tiempo que se emplea que puede ralentizar el sistema.

Los objetos almacenados son un conjunto de sentencias de SQL que ya se guardan compiladas, es decir en el 
lenguaje que entiende el motor de la BBDD, de forma tal que el analizador de consultas no tiene que pensar como
ejecutar esa sentencia, porque el plan de ejecucion ya esta guardado, compilado, conjuntmanete con todas las demas sentencias.

Tipos de objetos almacenados:
1. Funciones
2. Porcedimientos almacenados

3. Triggers o disparadores (Son creados por los DBA y odiados por los programadores). Realmente las reglas del negocio se implementan en los trigger
4. Eventos
*/

/*
¿Qué es una funcion almacenada o funcion definida por el usuario UDF?, en adelante simplemente función.
Es un objeto que se crea con la sentencia CREATE FUNCTION y se invoca con SELECT o dentro de una expresion.
Una funcion ouede tener cero o muchas parametrois de entrada y siempre tiene que devoiover un valor,
asociado al nmombre de la función
*/

/*
¿Qué es un procedimiento almacenado (Stored Procedure)?, en adelante SP.
Es un objeto que se crea con la sentencia CREATE PROCEDURE y se invoca con la sentencia CALL. Un SP puede tener 
cero o muchos parametros de entrada y cero o muchos valores de salida.
*/

/*CREACIÓN DE OBJETOS ALMACENADOS*/
/*Los SP se guardan a nivel de BBDD no a nivel de tabla*/
-- Creación de nuestro primer SP

-- 1.SP. Listar productos de una gama completa
/*
DELIMITER: Para defirnir un SP es necesario modificar temporalmente el caracter separador qeu se utiliza para dleimitar 
las sentencias de SQL el ";" en este caso
*/
use jardineria;
-- Invocar SP Listar_productos
set @x = 'herramientas';
call Listar_productos (@x);

CALL `jardineria`.`Listar_productos`(<{in gama_producto varchar(50)}>);


-- 2.SP. Crear otro SP:
-- Contar los productos de una gama que se recibe como parametro y devolver el resultado

-- Variante 1.
-- -----------------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `Contar_Productos`(in gama varchar(50), out total int)
BEGIN
	select count(*) into total
    from producto p
    where p.gama = gama;
END$$
DELIMITER ;


set @resultado = 0;
call Contar_Productos(@x, @resultado);
select @resultado `Total de productos`;

SELECT CONCAT('El total del producto de la gama ', @x, ' es: ', @resultado) Mensaje;

-- Variante 2. otra version SP
-- -----------------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `Contar_Productos`(in gama varchar(50), out total int)
BEGIN
	set total = (
		select count(*) into total 
        from producto p 
        where p.gama = gama
        );
END$$
DELIMITER ;

-- Variante 3. clausula into se ubica al final de la consulta, lo cyual es muy util cundo queremos devolver varios valores
-- -----------------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `Contar_Productos`(in gama varchar(50), out total int)
BEGIN
	select count(*) into total 
    from producto p 
    where p.gama = gama 
    into total;
END$$
DELIMITER ;


/*
PARAMETROS DE UN PROCEDIMIENTO ALMACENADO
1. Entrada (IN): Se indica la palabra IN delante del nombre del parametro. Los paerametros de entrada NO pueden cambiar su
valor dentro de procedimineto, es decir, no se pueden modificar. en lso lenguajes de programacion como JAVA seria equivalente a 
pasar un parametro por valor.
2. Salida (OUT): Se indica poniendo la palabra out delante del nombre del parametro. cuando se invoca el SP empiezan con un valor incial
y cuando finaliza la ejecucion puede terminar con una valor diferente. En programacion es equivalente a pasar un parametro por referencia
(Pasar la direccion en lugar del valor del parametro)
3.Entrada/Salida (INOUT): Es una combinacion de los tipos IN y OUT
*/

/*TIPOS DE VARIABLE EN MySQL, (y en SQL general)*/
/*
	1. Variables locales: Se declaran usando DECLARE dentro de un SP, funcion o triggeer, Sintaxis:ç
		DECLARE total INT UNSIGNED DEAFULT 10; el ambito (scope) de validez de u7na variable local es el bloque (BEGIN .. END)
    2. Variables definidas por el usuario en el ambito de sesion: Se declaran precedirdas por el caracter @ y tienen validez durante la sesion
    3. Variables del sistema: Se utilizan para ka configuracion de MySQL, y se declaran precedidas de @@. 
    No se recomineda utilizar estos caracteres para declarar una variabe de sesion. Ejemplo de vsriable de sistema, 
    seria la siguiente, la que hemos usado para establecer el idioma del sistema. Ejemplo:
		set @@GLOBAL.lc_time_names = 'es_ES'
*/

/*
CREACION DE NUESTRA PRIMERA FUNCION
Para ver la sintaxis revisar la docu oficial: https://dev.mysql.com/doc/refman/8.4/en/create-procedure.html
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `contar_productos`(gama varchar(50)) RETURNS int
    DETERMINISTIC
BEGIN
	declare resultado int unsigned default 0;
    set resultado = (
		select count(*)
        from pedido p
        where p.gama = gama
    );
RETURN resultado;
END$$
DELIMITER ;

-- LLAMADO A FUNCIÓN
set @xx = `jardineria`.`contar_productos`("Frutales");
select @xx;

select contar_productos("herramientas");

-- Se puede usar dentro de un concat
select concat("El total de productos de la gama es: ", contar_productos("Ornamentales")) Mensaje;

/*
	CARACTERISTICAS DE LA FUNCION
    Despues de la definicion del tipo de dato que devolvera la funcion (RETURNS), tenemos que indicar las
    caracteristicas de la funcion. Las opciones disponibles son las siguientes:
    
    DETERMINISTIC: Una funcion es determinista si y solo si devuelve siempre el mismo resultado cuando se 
    utilizan los mismos parámetros de entrada
    
    NOT DETERMINISTIC: Una funcion NO determinista si NO siempre devuelve el mismo resultado, aunque se utilicen
    los mismos parametros de entrada. En muchos sistemas de Gestion de BBDD, es la caracteristica que se 
    selecciona por defecto si no se establece una caracteristica concreta. pero en MySQL NO, 
    hay que explicitamente establecer esta caracteristica.
    
    CONTAINS SQL: Indica que la funcion contiene sentencias de SQL, pero no contiene sentencias de 
    Manipulacion de datos (DML, Data Manipulation Language) y tambien existe el grupo DDL (Data Definition Language)
    
    NO SQL: La funcion NO contiene sentencias SQL
    
    READS SQL DATA: Indica que la funcion NO modifica los datos de la base de datos y que contiene sentencias de lectura
    de datos como sentencia SELECT.
    
    MODIFIES SQL DATA: Indica que la funcion SI puede modificar los datos de las tablas de la BBDD, puestos que
    contine sentencias INSERT, DELETE, UPDATE
*/





















