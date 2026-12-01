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
    until done
    end repeat;
    
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad`();

table alumnos;


