#!/usr/bin/env python3
"""
读取 ontology/ontology.jsonld，解析图谱数据，
注入 templates/visualization_3d_template.html 模板，
输出 visualization_3d.html。

数据解析逻辑复用 build_visualization.py。
"""

import os
import sys

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(BASE_DIR, "scripts"))

from build_visualization import load_graph, build_graph_data, generate_js, ONTOLOGY_PATH

TEMPLATE_3D_PATH = os.path.join(BASE_DIR, "templates", "visualization_3d_template.html")
OUTPUT_3D_PATH = os.path.join(BASE_DIR, "visualization_3d.html")


def main():
    if not os.path.exists(ONTOLOGY_PATH):
        print(f"Error: {ONTOLOGY_PATH} not found", file=sys.stderr)
        sys.exit(1)
    if not os.path.exists(TEMPLATE_3D_PATH):
        print(f"Error: {TEMPLATE_3D_PATH} not found", file=sys.stderr)
        sys.exit(1)

    graph_entries = load_graph()
    nodes, links = build_graph_data(graph_entries)

    js_data = generate_js(nodes, links)

    with open(TEMPLATE_3D_PATH, "r", encoding="utf-8") as f:
        template_3d = f.read()

    output_3d = template_3d.replace("/* __GRAPH_DATA__ */", js_data)

    with open(OUTPUT_3D_PATH, "w", encoding="utf-8") as f:
        f.write(output_3d)

    node_types = {}
    for n in nodes:
        node_types[n["type"]] = node_types.get(n["type"], 0) + 1
    type_summary = ", ".join(f"{t}: {c}" for t, c in sorted(node_types.items()))
    print(f"visualization_3d.html generated: {len(nodes)} nodes ({type_summary}), {len(links)} links")


if __name__ == "__main__":
    main()
