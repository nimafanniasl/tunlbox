#!/usr/bin/bash

if [ ! -d ./bin/sing-box ] ; then
    mkdir -p ./bin
    wget https://github.com/SagerNet/sing-box/releases/download/v1.13.13/sing-box-1.13.13-linux-arm64.tar.gz -O sing-box.tar.gz
    tar -xzf ./sing-box.tar.gz -C ./bin
    mv ./bin/sing-box-*-linux-arm64 ./bin/sing-box
    rm ./sing-box.tar.gz
fi

export CLICKABLE_FRAMEWORK=ubuntu-touch-24.04-1.x
export NUM_PROCS=5 

clickable build --skip-review
clickable install
clickable launch
clickable logs