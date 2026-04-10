#!/bin/bash

if [ $# -ne 2 ]; then
    echo -e "\n"
    echo "Quantidade de argumentos inválidos"
    echo "Necessário 2 argumentos"
    exit 1
fi

function verifica_pasta(){
    if [ ! -d "$1" ]; then
        echo -e "Pasta : \"$1\"\nInválida" ; exit 1
    fi
}


# Pasta com os arquivos de vídeos.
pasta=$1
verifica_pasta "$pasta"

# Pasta onde os vídeos seram convertidos.
pasta_saida=$2
verifica_pasta "$pasta_saida"


# Exibe uma mensagem com dialog.
function mensagem_dialog(){
    local titulo=$1
    local mensagem=$2

    if [ ${#mensagem} -ge ${#titulo} ]; then
        local largura=$[ ${#mensagem} + 10 ]
    else
        local largura=$[ ${#titulo} + 10 ]
    fi

    TERM=linux dialog --title "$titulo" --msgbox "$mensagem" 5 $largura
}


# Coleta os arquivos de uma pasta e coloca ':' para separar os arquivos.
function coleta_arquivos(){
    local pasta_completa=$(realpath "$1")
    local extensao="$2"
    local arquivos=$(find "$pasta_completa" -type f \
          -iregex "^.*\.${extensao}" 2> /dev/null \
                     | sort)
    local string=$(paste -sd: <<< "$arquivos")
    echo "$string"
}


# Cria pasta de logs.
pasta_log="$HOME/.log/ffmpeg"
if [ ! -d $pasta_log ]; then
    mkdir $pasta_log
fi


# Defini os padrões dos vídeos (IMPORTANTE!).
function ffmpeg_conversor(){
    local video=$1
    local legenda=$2
    local nome_com_extensao=$(basename "$video")
    local nome=${nome_com_extensao%.*}
    local extensao=".mp4"

    local video1="-map 0:v:0"
    local audio1="-map 0:a:0"
    local audio2="-map 0:a:1"
    local legenda1="-map 0:s:0"
    local legenda2="-map 0:s:1"
    local config="-c:v libx265 -c:a aac -c:s mov_text -crf 23"
    local preset="-preset veryslow"
    local escala="-vf scale=-2:480"

    local eng=("eng" "en-us")
    local por=("por" "pt-br")
    local jpn=("jpn" "ja-jp")


    ffmpeg -i "$video"   \
        ${config}        \
        ${preset:+}      \
        ${escala:+}      \
        ${video1} ${audio1} ${audio2:+} ${legenda1} ${legenda2:+} \
        -metadata title="${nome}" \
        -metadata:s:v:0 language=${eng[0]} \
        -metadata:s:v:0 title=${eng[1]}    \
        -metadata:s:a:0 language=${por[0]} -metadata:s:a:1 language=${eng[0]}  \
        -metadata:s:a:0 title=${por[1]}    -metadata:s:a:1 title=${eng[1]}     \
        -metadata:s:s:0 language=${por[0]} -metadata:s:s:1 language=${eng[0]}  \
        -metadata:s:s:0 title=${por[1]}    -metadata:s:s:1 title=${eng[1]}     \
        -disposition:a:0 default -disposition:a:1 0 \
        -disposition:s:0 default -disposition:s:1 0 \
        "${pasta_saida}/${nome}${extensao}"
}


# Defini os padrões dos vídeos com legendas (IMPORTANTE!).
function ffmpeg_conversor_com_legenda(){
    local video=$1
    local legenda=$2
    local nome_com_extensao=$(basename "$video")
    local nome=${nome_com_extensao%.*}
    local extensao=".mp4"

    local video1="-map 0:v:0"
    local audio1="-map 0:a:0"
    local audio2="-map 0:a:1"
    local legenda1="-map 0:s:0"
    local legenda2="-map 0:s:1"
    local legenda_ext="-map 1:0"
    local config="-c:v libx265 -c:a aac -c:s mov_text -crf 23"
    local preset="-preset veryslow"
    local escala="-vf scale=-2:480"

    local eng=("eng" "en-us")
    local por=("por" "pt-br")
    local jpn=("jpn" "ja-jp")

    ffmpeg -i "$video" -i "$legenda" \
        ${config}        \
        ${preset:+}      \
        ${escala:+}      \
        ${video1} ${audio1} ${audio2:+} \
        ${legenda_ext} ${legenda1:+} ${legenda2:+} \
        -metadata title="${nome}" \
        -metadata:s:v:0 language=${eng[0]} \
        -metadata:s:v:0 title=${eng[1]}    \
        -metadata:s:a:0 language=${por[0]} -metadata:s:a:1 language=${eng[0]}  \
        -metadata:s:a:0 title=${por[1]}    -metadata:s:a:1 title=${eng[1]}     \
        -metadata:s:s:0 language=${por[0]} -metadata:s:s:1 language=${eng[0]}  \
        -metadata:s:s:0 title=${por[1]}    -metadata:s:s:1 title=${eng[1]}     \
        -disposition:a:0 default -disposition:a:1 0 \
        -disposition:s:0 default -disposition:s:1 0 \
        "${pasta_saida}/${nome}${extensao}"
}


# Converte os arquivos de vídeos (Função Principal).
function converter(){
    local string_videos=$(coleta_arquivos \
                        "$pasta" "\(mp4\|mov\|avi\|wmv\|mkv\|webm\|mpg\|mpeg\)")
    local string_legendas=$(coleta_arquivos \
                        "$pasta" "\(srt\)")

    IFS=: read -r -a videos   <<< "$string_videos"
    IFS=: read -r -a legendas <<< "$string_legendas"

    contador=0
    for v in "${videos[@]}"; do
        if [ -n "$string_legendas" ]; then
            ffmpeg_conversor_com_legenda "$v" "${legendas[$contador]}"
        else
            ffmpeg_conversor "$v"
        fi

        let contador+=1
    done
}


converter
# mensagem_dialog "Conversão de Vídeos com FFMPEG" "Vídeos convertidos"


# Tags
# Brasil         : ("por", "pt-br")
# Estados Unidos : ("eng", "en-us")
# Japão          : ("jpn", "ja-jp" )




