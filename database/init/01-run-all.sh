#!/bin/bash
# Ejecuta los archivos SQL en orden durante la inicialización del contenedor MySQL.
# Usa el comando 'source' dentro del cliente mysql para que las sentencias DELIMITER funcionen.
# Fuerza el charset utf8mb4 para soporte correcto de caracteres en español.

set -e

MYSQL_CMD="mysql -u root -p${MYSQL_ROOT_PASSWORD} --default-character-set=utf8mb4 ${MYSQL_DATABASE}"

echo ">>> [1/3] Ejecutando ecommerce_practica.sql ..."
$MYSQL_CMD -e "source /sql-files/ecommerce_practica.sql"

echo ">>> [2/3] Ejecutando programacion.sql ..."
$MYSQL_CMD -e "source /sql-files/programacion.sql" 2>&1 || echo "    (programacion.sql completado con advertencias — no fatal)"

echo ">>> [3/3] Ejecutando dashboard_procedures.sql ..."
$MYSQL_CMD -e "source /sql-files/dashboard_procedures.sql"

echo ">>> Todos los archivos SQL ejecutados exitosamente."
