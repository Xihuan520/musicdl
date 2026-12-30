#!/bin/bash
# 公共变量：所有脚本前 source 本文件
export UP_OWNER=CharlesPikachu
export UP_REPO=musicdl
export UP="$UP_OWNER/$UP_REPO"
export UP_URL="https://github.com/$UP.git"
export MY_OWNER=Xihuan520
export MY_REPO=musicdl
export MY="$MY_OWNER/$MY_REPO"
export MY_URL="https://github.com/$MY.git"
export WORK="${WORK:-$HOME/musicdl-mirror}"
export STAMP="${STAMP:-20261231}"
export BARE="$WORK/upstream-$UP_REPO.git"
export TREE="$WORK/work"
mkdir -p "$WORK"
