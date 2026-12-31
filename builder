#!/bin/env bash

path=$(pwd)

if [[ -d "${path}/source/" ]];then
    rm -fr "${path}/source/"
fi

mkdir -p source

cp -fr "$HOME/.config/quickshell/"* "${path}/source/"