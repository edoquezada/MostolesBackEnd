drop database if exists cursores;
create database cursores;
use cursores;

-- ----------------------------------------------------------------------------
create table alumnos (
	id int unsigned primary key,
    nombre varchar(20),
    apellido1 varchar(20),
    apellido2 varchar(20),
    fecha_nacimiento date
);

INSERT INTO alumnos (id, nombre, apellido1, apellido2, fecha_nacimiento) VALUES
(1, 'Carlos', 'Gómez', 'López', '1990-05-14'),
(2, 'María', 'Fernández', 'Ruiz', '1985-11-23'),
(3, 'Javier', 'Martínez', 'Sánchez', '2002-02-08'),
(4, 'Laura', 'Pérez', 'García', '1998-07-30'),
(5, 'Elena', 'Rodríguez', NULL, '2010-12-01');

-- ----------------------------------------------------------------------------
alter table alumnos add column edad int;

-- ----------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `calcular_edad`(fecha date) RETURNS int
    NO SQL
BEGIN
	declare anhos int;
    declare fechaHoy date default curdate();
    
    set anhos = TIMESTAMPDIFF(YEAR, fecha, CURDATE());    
    -- TIMESTAMPDIFF calcula diferencia de edad por valor y devuelve un entero en el tipo de valor que quiera (MONTH, DAY, MINUTES, ...)
    -- en este caso años (YEAR), el segundo parametro es la fecha de inicio y el tgerco la fecha de final
    -- (YEAR, fecha entrante, current date)
    
RETURN anhos;
END$$
DELIMITER ;

SELECT calcular_edad('1975-08-11') `Años de existencia`;

SELECT id, nombre, fecha_nacimiento, calcular_edad(fecha_nacimiento) Edad
from alumnos
where id = 3;

-- ----------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad`()
BEGIN
	declare done int default false;
	declare a int unsigned;
    declare b date;
    
    declare cur1 cursor for select id, fecha_nacimiento from alumnos;
    
    declare continue handler for not found set done = true;
    
    open cur1;
    
    repeat
		fetch cur1 into a, b;
        
        if not done then        
			update alumnos
            set edad = calcular_edad(b)
            where id = a;
        end if;
    until done end repeat;
    
    close cur1;    
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad`();

table alumnos;  

/* :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::: */
-- Ejercicio 2
/* :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::: */

use cursores;
alter table alumnos add column email varchar(50);

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_email`(
    IN entry_id INT, 
    IN entry_dominio VARCHAR(50), 
    OUT entry_email VARCHAR(100)
)
BEGIN
	declare nombre_sp varchar(50);
    declare apellido1_sp varchar(50);
    declare apellido2_sp varchar(50);
    
    select nombre, apellido1, apellido2
    into nombre_sp, apellido1_sp, apellido2_sp
    from alumnos
    where entry_id = id;
    
    set entry_email = lower(concat(SUBSTRING(nombre_sp, 1, 1), SUBSTRING(apellido1_sp, 1, 3), SUBSTRING(apellido2_sp, 1, 3), '@', entry_dominio));
	
END$$
DELIMITER ;

CALL `cursores`.`crear_email`(2, 'correo.com', @correo);
select @correo;

-- ----------------------------------------------------------------------------
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_email`(entry_dominio VARCHAR(50))
BEGIN
	declare done int default false;
	declare a int unsigned;
    declare out_email varchar(50);
    
    declare cur1 cursor for select id from alumnos;
    
    declare continue handler for not found set done = true;
    declare continue handler for 1062 begin end;
    
    open cur1;
    
    repeat
		fetch cur1 into a;        
        if not done then   
				CALL `cursores`.`crear_email`(a, entry_dominio, out_email);
				update alumnos
				set email = out_email
				where id = a;
        end if;
    until done end repeat;
    
    close cur1; 
END$$
DELIMITER ;

alter table alumnos add unique (email);
CALL `cursores`.`actualizar_columna_email`('correo.com');


/* :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::: */
-- Ejercicio 3
/* :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::: */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_lista_emails_alumnos`()
BEGIN
    select group_concat(email separator ';') `Lista de emails`
    from alumnos;
END$$
DELIMITER ;

CALL `cursores`.`crear_lista_emails_alumnos`();









