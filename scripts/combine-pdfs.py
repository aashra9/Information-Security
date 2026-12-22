#!/usr/bin/env python3
"""Merge PDFs while keeping bookmarks and internal links.

Each source document's named destinations are rewritten to direct page
references before merging, so identically named destinations in different
documents (every LaTeX book has "toc" or "section.1.1") cannot cross-link.

Usage: combine-pdfs.py <output.pdf> <input1.pdf> [input2.pdf ...]
"""
import argparse
import contextlib
import io
import logging
import sys

try:
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import ArrayObject, NameObject, NumberObject
except ImportError:
    sys.exit("pypdf is required: python3 -m pip install pypdf")


def rewrite_named_destinations(writer, reader, offset):
    """Replace named GoTo destinations with direct page references."""
    ref_index = {
        (p.indirect_reference.idnum, p.indirect_reference.generation): i
        for i, p in enumerate(reader.pages)
    }
    dests = reader.named_destinations

    def direct_array(name):
        """The original destination with its page swapped for the merged one.

        The array is [page /XYZ left top zoom] (page first!); keeping the
        original type, coordinates, and zoom means the viewer jumps to the
        exact spot, not just to the page.
        """
        dest = dests[name]
        ref = dest.page.indirect_reference
        target = offset + ref_index[(ref.idnum, ref.generation)]
        page_ref = writer.pages[target].indirect_reference
        if dest.dest_array:
            rest = [x.get_object() if hasattr(x, "get_object") else x
                    for x in dest.dest_array[1:]]
        else:
            rest = [NameObject("/XYZ"), NumberObject(0), NumberObject(0), NumberObject(0)]
        return ArrayObject([page_ref] + rest)

    for page in writer.pages[offset:]:
        if "/Annots" not in page:
            continue
        for annot in page["/Annots"]:
            obj = annot.get_object()
            if obj.get("/Subtype") != "/Link":
                continue
            action = obj.get("/A")
            if action is not None and action.get("/S") == "/GoTo":
                name = action.get("/D")
                if isinstance(name, str) and name in dests:
                    action[NameObject("/D")] = direct_array(name)
            name = obj.get("/Dest")
            if isinstance(name, str) and name in dests:
                obj[NameObject("/Dest")] = direct_array(name)


def merge(paths, out):
    # pypdf logs one "Annotation sizes differ" warning per page; it is about
    # its internal bookkeeping, not about the output being wrong.
    logging.getLogger("pypdf").setLevel(logging.ERROR)
    writer = PdfWriter()
    for path in paths:
        reader = PdfReader(path)
        offset = len(writer.pages)
        # pypdf prints one line per page about annotation arrays; keep it quiet.
        with contextlib.redirect_stdout(io.StringIO()):
            writer.append(reader, import_outline=True)
        rewrite_named_destinations(writer, reader, offset)
    with open(out, "wb") as fh:
        writer.write(fh)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("output")
    parser.add_argument("inputs", nargs="+")
    args = parser.parse_args()
    merge(args.inputs, args.output)


if __name__ == "__main__":
    main()
