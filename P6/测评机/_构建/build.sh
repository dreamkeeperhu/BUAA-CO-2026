#!/bin/bash
# 使用自备的北航版 MARS 编译日志器。可选参数为测评机输出目录。
set -eu

judge_dir=$(cd "$(dirname "$0")/.." && pwd)
out_dir=${1:-"$judge_dir"}
mars_jar=${MARS_JAR:-"$judge_dir/Mars_cl.jar"}

if [ ! -f "$mars_jar" ]; then
  printf '缺少北航版 MARS jar：%s\n' "$mars_jar" >&2
  exit 1
fi

mkdir -p "$out_dir/_co"
out_dir=$(cd "$out_dir" && pwd)
javac --release 8 -encoding UTF-8 -cp "$mars_jar" -d "$out_dir/_co" "$judge_dir/CoLog.java"
if [ "$out_dir" != "$judge_dir" ]; then
  cp "$judge_dir/CoLog.java" "$judge_dir/co_tool.ps1" "$judge_dir/gen.bat" "$judge_dir/run.bat" "$out_dir/"
  cp "$judge_dir/co_tb.v" "$out_dir/co_tb.v"
fi
