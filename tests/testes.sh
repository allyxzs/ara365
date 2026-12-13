#!/bin/sh
# Verificações de integração do ARA 365 (o núcleo numérico é
# testado dentro do Octave, via `./bin/ara365 test`).
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR"
falhas=0
total=0
confere() {
  total=$((total + 1))
  if [ "$2" != "$3" ]; then
    echo "FALHOU: $1 (obtido=$2 esperado=$3)"
    falhas=$((falhas + 1))
  fi
}
confere "versão" "$(./bin/ara365 --version)" "ARA 365 1.0.0"
confere "api-esfera K" \
  "$(./bin/ara365 api-esfera 2 60 | grep -o '"K":[0-9.]*')" \
  '"K":0.250000'
confere "api-toro K interno" \
  "$(./bin/ara365 api-toro 3 1 180 | grep -o '"K":[-0-9.]*')" \
  '"K":-0.500000'
confere "api-distancia São Paulo-Rio" \
  "$(./bin/ara365 api-distancia 6371 -23.55 -46.63 -22.91 -43.17 | grep -o '"distancia":[0-9.]*')" \
  '"distancia":360.623881'
confere "api-exponencial lon" \
  "$(./bin/ara365 api-exponencial 1 0 0 90 1.047198 | grep -o '"lon":[0-9.]*')" \
  '"lon":60.000026'
confere "grafico é o gerador Octave" \
  "$(./bin/ara365 grafico | md5sum | cut -d' ' -f1)" \
  "$(md5sum assets/grafico.svg | cut -d' ' -f1)"
confere "grafico tem sondagens" \
  "$(grep -c 'Sondagens de curvatura' assets/grafico.svg)" "1"
confere "página tem formulários" \
  "$(./bin/ara365 pagina | grep -c '<form')" "4"
confere "página aponta o gráfico da API" \
  "$(./bin/ara365 pagina | grep -c '/api/grafico.svg')" "1"
confere "página menciona ARA 365" \
  "$(./bin/ara365 pagina | grep -c 'ARA 365')" "3"
echo "$((total - falhas))/$total testes de integração passaram"
[ "$falhas" -eq 0 ]
