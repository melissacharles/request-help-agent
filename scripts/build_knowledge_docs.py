"""Builds the Word documents in knowledge/ from the Markdown sources in knowledge/src.

The agent's knowledge source is a SharePoint library, and Word files give the best answers
there. The Markdown copies keep the content readable in git.

Usage: python3 scripts/build_knowledge_docs.py   (needs: pip install python-docx)
"""
import pathlib
import re

from docx import Document

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "knowledge" / "src"
OUT = ROOT / "knowledge"


def add_inline(paragraph, text):
    # Supports **bold** only, which is all the sources use.
    for i, part in enumerate(re.split(r"\*\*(.+?)\*\*", text)):
        if part:
            paragraph.add_run(part).bold = i % 2 == 1


def build(md_path):
    doc = Document()
    lines = md_path.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip("|").split("|")]
                if not all(set(c) <= set("-: ") for c in cells):
                    rows.append(cells)
                i += 1
            table = doc.add_table(rows=len(rows), cols=len(rows[0]))
            table.style = "Table Grid"
            for r, cells in enumerate(rows):
                for c, value in enumerate(cells):
                    cell_paragraph = table.cell(r, c).paragraphs[0]
                    add_inline(cell_paragraph, value)
                    if r == 0:
                        for run in cell_paragraph.runs:
                            run.bold = True
            continue
        if line.startswith("# "):
            doc.add_heading(line[2:], level=1)
        elif line.startswith("## "):
            doc.add_heading(line[3:], level=2)
        elif re.match(r"^\d+\. ", line):
            add_inline(doc.add_paragraph(style="List Number"), re.sub(r"^\d+\. ", "", line))
        elif line.startswith("- "):
            add_inline(doc.add_paragraph(style="List Bullet"), line[2:])
        elif line.strip():
            add_inline(doc.add_paragraph(), line)
        i += 1
    title = lines[0].lstrip("# ").strip()
    doc.core_properties.title = title
    out = OUT / f"{title}.docx"
    doc.save(out)
    return out


if __name__ == "__main__":
    for md in sorted(SRC.glob("*.md")):
        print("Built", build(md).name)
