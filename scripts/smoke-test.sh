#!/usr/bin/env bash

set -u

cd "$(dirname "$0")/.."

BLOG="https://blog.cafearoma.test"
WIKI="https://wiki.cafearoma.test"

OK=0
FALLOS=0

comprobar() {
    nombre="$1"
    esperado="$2"
    url="$3"

    obtenido=$(curl -k -sS -o /dev/null -w "%{http_code}" \
        --max-time 10 "$url" 2>/dev/null || true)

    if [ "$obtenido" = "$esperado" ]; then
        echo "OK    $nombre ($obtenido)"
        OK=$((OK + 1))
    else
        echo "ERROR $nombre (esperado: $esperado, obtenido: $obtenido)"
        FALLOS=$((FALLOS + 1))
    fi
}

echo "=================================="
echo " PRUEBAS DE HUMO - CAFE AROMA"
echo "=================================="

echo ""
echo "BLOG (WORDPRESS)"

comprobar "Portada" 200 "$BLOG/"
comprobar "Inicio de sesion" 200 "$BLOG/wp-login.php"
comprobar "Escritorio exige login" 302 "$BLOG/wp-admin/"
comprobar "Feed RSS" 200 "$BLOG/feed/"
comprobar "API REST" 200 "$BLOG/wp-json/"

echo ""
echo "SEGURIDAD DE WORDPRESS"

comprobar "XML-RPC bloqueado" 403 "$BLOG/xmlrpc.php"
comprobar "Readme bloqueado" 403 "$BLOG/readme.html"
comprobar "PHP en uploads bloqueado" 403 "$BLOG/wp-content/uploads/prueba.php"
comprobar "Archivo .env bloqueado" 403 "$BLOG/.env"

echo ""
echo "WIKI (MEDIAWIKI)"

comprobar "Wiki pide inicio de sesion" 200 "$WIKI/"

echo ""
echo "=================================="
echo " RESULTADO FINAL"
echo "=================================="

echo "Correctas: $OK"
echo "Fallidas: $FALLOS"

if [ "$FALLOS" -gt 0 ]; then
    echo "Hay pruebas que necesitan revision."
    exit 1
else
    echo "Todas las pruebas han pasado."
    exit 0
fi