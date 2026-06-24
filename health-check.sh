#!/usr/bin/env bash
#
# health-check.sh - Verifica la salud básica de un servidor Linux
#
# Uso: ./health-check.sh [-d DISK_THRESHOLD] [-m MEM_THRESHOLD] [-s "servicio1,servicio2"]
#
# Exit codes:
#   0 = todo OK
#   1 = al menos un check falló
#   2 = error de uso/argumentos

set -euo pipefail

# --- Configuración por defecto ---
DISK_THRESHOLD=80
MEM_THRESHOLD=80
SERVICES=""
EXIT_CODE=0

# --- TODO 1: parseo de argumentos ---
# Pista: usa getopts para leer -d, -m, -s
# while getopts "d:m:s:" opt; do
#   case $opt in
#     d) DISK_THRESHOLD=$OPTARG ;;
#     ...
#   esac
# done

# --- TODO 2: check_disk ---
# Pista: `df -h /` o `df --output=pcent /` te da el % usado.
# Compáralo contra DISK_THRESHOLD. Si lo supera: imprime warning y EXIT_CODE=1
check_disk() {
  valor=$(df --output=pcent / | tail -1 | tr -d ' %')
  if [ "$valor" -gt "$DISK_THRESHOLD" ]; then
    echo "WARNING: uso de disco al ${valor}% (umbral: ${DISK_THRESHOLD}%)"
    EXIT_CODE=1
  else
    echo "OK: uso de disco al ${valor}%"
  fi
}

# --- TODO 3: check_memory ---
# Pista: `free -m` te da total/usado en MB. Calcula el % y compáralo.
check_memory() {
	total=$(free -m | awk '/Mem:/ {print $2}')
	used=$(free -m | awk '/Mem:/ {print $3}')
	resultado=$((used*100/total))
	if [ "$resultado" -gt "$MEM_THRESHOLD" ]; then
	echo "WARNING: uso de memoria al ${resultado}% (umbral: ${MEM_THRESHOLD}%)"
	EXIT_CODE=1
	else
	echo "OK: uso de memoria al ${resultado}%"
	fi
}

# --- TODO 4: check_services ---
# Pista: `systemctl is-active <servicio>` devuelve "active" o "inactive".
# Recorre SERVICES separando por comas (IFS=',') y reporta los que fallen.
check_services() {
  :
}

# --- Reporte final ---
echo "=== Health check $(date '+%Y-%m-%d %H:%M:%S') ==="
check_disk
check_memory
check_services

if [ "$EXIT_CODE" -eq 0 ]; then
  echo "Todo OK"
else
  echo "Se encontraron problemas"
fi

exit "$EXIT_CODE"
