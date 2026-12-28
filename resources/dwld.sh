#!/bin/bash
# $1 : adresses des fichiers audio, séparées par des virgules
# $2 : fichier mp3 à produire

tmp=$(mktemp -d /tmp/ayat.XXXXXX) || exit 1
trap 'rm -rf "$tmp"' EXIT

i=0
IFS=',' read -ra files <<< "$1"
for addr in "${files[@]}"
do
    # numérotation fixe pour garder l'ordre des versets
    name=$(printf '%04d.mp3' "$i")
    wget -q -O "$tmp/$name" "$addr" && echo "file '$tmp/$name'" >> "$tmp/mylist.txt"
    i=$((i + 1))
done

[ -s "$tmp/mylist.txt" ] || exit 1
ffmpeg -y -loglevel error -f concat -safe 0 -i "$tmp/mylist.txt" -c copy "$tmp/result.mp3" < /dev/null && mv -f "$tmp/result.mp3" "$2" && chmod 644 "$2"
