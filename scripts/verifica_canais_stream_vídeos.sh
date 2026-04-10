#!/bin/bash

caminho=$1

function busca_arquivos(){
    pasta=$1
    regex="^.*\.\(mp4\|mov\|avi\|wmv\|mkv\|webm\|mpg\|mpeg\)$"
    arquivos=$(find "$pasta" -type f -regex "$regex" | sort)
    arquivos_ponto=$(paste -sd: <<< "$arquivos")

    if [ -d "$pasta" ] && [ -n "$pasta" ] ; then
        echo "$arquivos_ponto"
    else
        echo "Caminho ${pasta} inválido!"
    fi
}


function entrega_streams(){
    contador=0
    IFS=: read -r -a lista <<< "$1"
    for i in "${lista[@]}"; do
        ((contador++))
        nome=$(basename "$i")
        echo "Arquivo $contador : $nome"
        ffprobe -hide_banner "$i" 2>&1 | grep Stream
        echo -e "\n"
    done
    echo -e "\nTotal de : $contador arquivos."
}


entrega_streams "$(busca_arquivos "$caminho")"
