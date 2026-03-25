#!/bin/bash
# Reporte de Salud - Neo's Edition
REPORT_FILE="data/status_report.txt"

{
  echo "--- INICIO DEL REPORTE ---"
  echo "🌡️ TEMP: $(vcgencmd measure_temp | cut -d= -f2 || echo 'N/A')"
  echo ""
  echo "📦 CONTENEDORES (Nombre | Estado):"
  # Sin IDs, sin puertos, solo lo que importa.
  docker ps -a --format "table {{.Names}}\t{{.Status}}"
  echo ""
  echo "📊 RAM (Top 3):"
  docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" | sort -hr -k 3 | head -n 4
  echo ""
  echo "💾 DISCO: $(df -h / | awk 'NR==2 {print $4" libres de "$2}')"
  echo ""
  echo "⚠️ ÚLTIMO ERROR SSL: $(docker logs nginx-proxy-manager 2>&1 | grep -i "error" | tail -n 1 | cut -c1-80)..."
  echo "--- FIN DEL REPORTE ---"
} | tee "$REPORT_FILE"

# 3. Permisos para que Morpheus (User 1000) pueda leerlo
chmod 644 "$REPORT_FILE"
