#!/bin/bash

nome_script="$0"

function ajuda(){
    echo "Esse é o menu de ajuda." ; echo
    echo "1) Como usar o script."
    echo "bash \"$0\" \"arquivo\" \"pasta_saída\" \"t_inicial\" \"t_final\""
    exit 0
}


if [ "$1" = "--help" ]; then
    ajuda
fi


# arquivo de origem.
arquivo="$1"

# Pasta de saída.
pasta="$2"

nome_com_extensao=$(basename "$arquivo")
nome=${nome_com_extensao%.*}

# Tempo de recorte.
t_start="$3"
t_stop="$4"


ffmpeg -ss "$t_start" -i "$arquivo" -c copy  -t "$t_stop" "$pasta/$nome_com_extensao"
