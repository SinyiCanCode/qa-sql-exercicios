#!/bin/bash
# Script de setup — cria o banco SQLite com schema + seed.
# Uso: bash setup.sh

set -e

DB_FILE="taskflow.db"

echo "🗑️  Removendo banco anterior (se existir)..."
rm -f "$DB_FILE"

echo "🏗️  Criando schema..."
sqlite3 "$DB_FILE" < schema/01-schema.sql

echo "🌱 Populando seed data..."
sqlite3 "$DB_FILE" < schema/02-seed.sql

echo ""
echo "✅ Banco criado: $DB_FILE"
echo ""
echo "Para rodar uma query:"
echo "   sqlite3 -header -column $DB_FILE < queries/01-usuarios-nunca-logaram.sql"
echo ""
echo "Para abrir shell interativo:"
echo "   sqlite3 $DB_FILE"
