#!/usr/bin/env python3
"""Restore the documented names in the P3–P7 CPU sources."""

import argparse
import json
import re
import shutil
from pathlib import Path
from xml.etree import ElementTree

REPO = Path(__file__).resolve().parents[1]
VERILOG_TOKEN = re.compile(
    r'(?P<comment>//[^\n]*|/\*[\s\S]*?\*/)'
    r'|(?P<string>"(?:\\[\s\S]|[^"\\\r\n])*")'
    r'|(?P<identifier>[A-Za-z_][A-Za-z0-9_$]*)'
)
COMMENT_WORD = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*(?:\.v\b)?')


def restore_logisim(source, names):
    project = ElementTree.parse(source)
    root = project.getroot()
    circuits = names["circuits"]
    main = root.find("main")
    main.set("name", circuits.get(main.get("name"), main.get("name")))

    for circuit in root.findall("circuit"):
        public_name = circuit.get("name")
        original_name = circuits.get(public_name, public_name)
        labels = names["labels"].get(public_name, {})
        circuit.set("name", original_name)
        circuit.find("a[@name='circuit']").set("val", original_name)
        for component in circuit.findall("comp"):
            name = component.get("name")
            if "lib" not in component.attrib and name in circuits:
                component.set("name", circuits[name])
            label = component.find("a[@name='label']")
            if label is not None and label.get("val") in labels:
                label.set("val", labels[label.get("val")])

    ElementTree.indent(project, space="  ")
    return ElementTree.tostring(root, encoding="utf-8", xml_declaration=True)


def restore_verilog(source, names):
    filenames = names["files"]
    identifiers = names["identifiers"]

    def resolve(match):
        if match.lastgroup == "comment":
            return COMMENT_WORD.sub(
                lambda word: filenames.get(word[0], identifiers.get(word[0], word[0])),
                match[0],
            )
        if match.lastgroup == "string":
            filename = match[0][1:-1]
            return '"' + filenames.get(filename, filename) + '"'
        return identifiers.get(match[0], match[0])

    return VERILOG_TOKEN.sub(resolve, source.read_text(encoding="utf-8")).encode("utf-8")


def main():
    parser = argparse.ArgumentParser(description="生成 P3–P7 的 CPU 阅读版")
    parser.add_argument("--output", type=Path, default=REPO / "CPU-阅读版",
                        help="指定一个尚不存在的输出目录")
    args = parser.parse_args()
    if args.output.exists() or args.output.is_symlink():
        parser.error(f"输出目录已存在，请用 --output 指定新目录：{args.output}")

    names = json.loads(Path(__file__).with_name("cpu_reading_map.json").read_text(encoding="utf-8"))
    outputs = {
        Path("P3/CPU.circ"): restore_logisim(REPO / "P3/CPU/CPU.circ", names["P3"]),
    }
    for stage in ("P4", "P5", "P6", "P7"):
        for source in sorted((REPO / stage / "CPU").glob("*.v")):
            filename = names[stage]["files"].get(source.name, source.name)
            output = Path(stage) / filename
            if output in outputs:
                parser.error(f"恢复后出现重名文件：{output}")
            outputs[output] = restore_verilog(source, names[stage])

    try:
        args.output.mkdir(parents=True, exist_ok=False)
    except FileExistsError:
        parser.error(f"输出目录已存在，请用 --output 指定新目录：{args.output}")
    try:
        for path, content in outputs.items():
            destination = args.output / path
            destination.parent.mkdir(exist_ok=True)
            destination.write_bytes(content)
    except OSError:
        shutil.rmtree(args.output, ignore_errors=True)
        raise
    print(f"已生成 {len(outputs)} 个 CPU 阅读版文件：{args.output.resolve()}")


if __name__ == "__main__":
    main()
