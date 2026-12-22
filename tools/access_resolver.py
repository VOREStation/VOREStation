#!/usr/bin/env python3
"""
Access resolver.

Turns the raw access numbers used in req_access / req_one_access (as found in
maps and code) back into their ACCESS_* defines and human readable names.

The data is parsed from the codebase at startup, so it never goes stale:
  - code/__defines/access.dm          -> ACCESS_* name <-> number
  - code/__defines/_access_defs.dm    -> region / access type names
  - code/game/jobs/access_datum.dm    -> /datum/access desc, region, type
  - code/__defines/*.dm               -> string defines used in descs (JOB_*)

Input accepts anything containing numbers, e.g.:
  12
  12, 5 13
  list(12,5)
  req_one_access = list(1,2,63)
  "12;5"
Text without numbers (e.g. "medical") searches defines and descriptions instead.

Usage: python3 tools/access_resolver.py [path/to/repo]
"""

import os
import re
import sys
import tkinter as tk
from tkinter import ttk, messagebox

DEFINE_RE = re.compile(r'^\s*#define\s+(\w+)\s+(.+?)\s*(?://(.*))?$')
NUMBER_RE = re.compile(r'-?\d+')


def default_repo_root():
	# tools/access_resolver.py -> repo root is one level up
	return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read_lines(path):
	with open(path, encoding="utf-8", errors="replace") as f:
		return f.read().splitlines()


class AccessData:
	def __init__(self, root):
		self.root = root
		self.by_id = {}       # id -> dict(define, comment, desc, region, type, datum)
		self.warnings = []
		self.load()

	def path(self, *parts):
		return os.path.join(self.root, *parts)

	def load(self):
		string_defines = self._load_string_defines()
		numeric_defines = {}  # ACCESS_* name -> id
		comments = {}

		# Access numbers
		for line in read_lines(self.path("code", "__defines", "access.dm")):
			m = DEFINE_RE.match(line)
			if not m:
				continue
			name, value, comment = m.group(1), m.group(2), m.group(3)
			if not NUMBER_RE.fullmatch(value):
				continue
			numeric_defines[name] = int(value)
			comments[name] = (comment or "").strip()

		# Region / type names
		regions, types = {}, {}
		defs_path = self.path("code", "__defines", "_access_defs.dm")
		if os.path.exists(defs_path):
			for line in read_lines(defs_path):
				m = DEFINE_RE.match(line)
				if not m or not NUMBER_RE.fullmatch(m.group(2)):
					continue
				name = m.group(1)
				if name.startswith("ACCESS_REGION_"):
					regions[name] = name[len("ACCESS_REGION_"):].title()
				elif name.startswith("ACCESS_TYPE_"):
					types[name] = name[len("ACCESS_TYPE_"):].title()

		for name, num in numeric_defines.items():
			self.by_id.setdefault(num, {
				"define": name,
				"comment": comments.get(name, ""),
				"desc": "",
				"region": regions.get("ACCESS_REGION_NONE", "None"),
				"type": types.get("ACCESS_TYPE_STATION", "Station"),
				"datum": "",
			})

		# Datums (/datum/access/xyz blocks)
		datum_path = self.path("code", "game", "jobs", "access_datum.dm")
		current = None
		blocks = []
		for line in read_lines(datum_path):
			m = re.match(r'^/datum/access/(\w+)\s*$', line)
			if m:
				current = {"datum": "/datum/access/" + m.group(1)}
				blocks.append(current)
				continue
			if current is None:
				continue
			if line and not line[0].isspace():
				current = None
				continue
			m = re.match(r'^\s+(id|desc|region|access_type)\s*=\s*(.+?)\s*$', line)
			if m:
				current[m.group(1)] = m.group(2)

		for block in blocks:
			raw_id = block.get("id")
			if raw_id is None:
				continue
			if NUMBER_RE.fullmatch(raw_id):
				num = int(raw_id)
			elif raw_id in numeric_defines:
				num = numeric_defines[raw_id]
			else:
				self.warnings.append(f"{block['datum']}: could not resolve id '{raw_id}'")
				continue
			entry = self.by_id.setdefault(num, {
				"define": raw_id if not NUMBER_RE.fullmatch(raw_id) else "",
				"comment": "",
				"desc": "",
				"region": regions.get("ACCESS_REGION_NONE", "None"),
				"type": types.get("ACCESS_TYPE_STATION", "Station"),
				"datum": "",
			})
			entry["datum"] = block["datum"]
			if "desc" in block:
				entry["desc"] = self._eval_string(block["desc"], string_defines)
			if "region" in block:
				entry["region"] = regions.get(block["region"], block["region"])
			if "access_type" in block:
				entry["type"] = types.get(block["access_type"], block["access_type"])

	def _load_string_defines(self):
		"""Collect #define NAME "string" from code/__defines so descs like JOB_PILOT resolve."""
		result = {}
		defines_dir = self.path("code", "__defines")
		for dirpath, _, files in os.walk(defines_dir):
			for fname in files:
				if not fname.endswith(".dm"):
					continue
				for line in read_lines(os.path.join(dirpath, fname)):
					m = re.match(r'^\s*#define\s+(\w+)\s+"((?:[^"\\]|\\.)*)"', line)
					if m:
						result[m.group(1)] = m.group(2)
		return result

	@staticmethod
	def _eval_string(expr, string_defines):
		"""Evaluate simple DM string expressions: "a", DEFINE, DEFINE + "b"."""
		out = []
		for part in re.split(r'\s*\+\s*', expr.strip()):
			if len(part) >= 2 and part.startswith('"') and part.endswith('"'):
				out.append(part[1:-1])
			elif part in string_defines:
				out.append(string_defines[part])
			else:
				out.append(part)
		return "".join(out)

	def search(self, text):
		text = text.lower()
		return sorted(
			num for num, e in self.by_id.items()
			if text in e["define"].lower()
			or text in e["desc"].lower()
			or text in e["comment"].lower()
			or text in e["datum"].lower()
			or text in e["region"].lower()
		)


class App(tk.Tk):
	COLUMNS = (
		("id", "ID", 60, tk.E),
		("define", "Define", 230, tk.W),
		("desc", "Description", 220, tk.W),
		("region", "Region", 100, tk.W),
		("type", "Type", 80, tk.W),
		("comment", "Comment", 260, tk.W),
	)

	def __init__(self, root_dir):
		super().__init__()
		self.root_dir = root_dir
		self.title("Access Resolver")
		self.geometry("1000x560")
		self.minsize(700, 350)

		self.mode = tk.StringVar(value="auto")
		self.query = tk.StringVar()
		self.status = tk.StringVar()
		self.summary = tk.StringVar()

		self._build()
		self.reload()
		self.query.trace_add("write", lambda *_: self.refresh())
		self.mode.trace_add("write", lambda *_: self.refresh())

	def _build(self):
		top = ttk.Frame(self, padding=8)
		top.pack(fill=tk.X)

		ttk.Label(top, text="Access number(s) or search text:").pack(side=tk.LEFT)
		entry = ttk.Entry(top, textvariable=self.query)
		entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=6)
		entry.focus_set()
		entry.bind("<Escape>", lambda _: self.query.set(""))
		ttk.Button(top, text="Paste", command=self.paste).pack(side=tk.LEFT)
		ttk.Button(top, text="Clear", command=lambda: self.query.set("")).pack(side=tk.LEFT, padx=(4, 0))
		ttk.Button(top, text="Reload", command=self.reload).pack(side=tk.LEFT, padx=(4, 0))

		modes = ttk.Frame(self, padding=(8, 0))
		modes.pack(fill=tk.X)
		ttk.Label(modes, text="Treat as:").pack(side=tk.LEFT)
		for value, label in (
			("auto", "Auto-detect"),
			("all", "req_access (ALL required)"),
			("any", "req_one_access (ANY one)"),
		):
			ttk.Radiobutton(modes, text=label, value=value, variable=self.mode).pack(side=tk.LEFT, padx=6)

		ttk.Label(self, textvariable=self.summary, padding=(8, 6), font=("TkDefaultFont", 10, "bold")).pack(fill=tk.X)

		table = ttk.Frame(self, padding=(8, 0))
		table.pack(fill=tk.BOTH, expand=True)
		self.tree = ttk.Treeview(table, columns=[c[0] for c in self.COLUMNS], show="headings", selectmode="extended")
		for key, label, width, anchor in self.COLUMNS:
			self.tree.heading(key, text=label)
			self.tree.column(key, width=width, anchor=anchor, stretch=key in ("desc", "comment"))
		self.tree.tag_configure("unknown", foreground="#c0392b")
		scroll = ttk.Scrollbar(table, orient=tk.VERTICAL, command=self.tree.yview)
		self.tree.configure(yscrollcommand=scroll.set)
		self.tree.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
		scroll.pack(side=tk.RIGHT, fill=tk.Y)
		self.tree.bind("<Double-1>", lambda _: self.copy_selection("define"))
		self.tree.bind("<Control-c>", lambda _: self.copy_selection("define"))

		bottom = ttk.Frame(self, padding=8)
		bottom.pack(fill=tk.X)
		ttk.Button(bottom, text="Copy defines", command=lambda: self.copy_selection("define")).pack(side=tk.LEFT)
		ttk.Button(bottom, text="Copy as list(...)", command=self.copy_as_list).pack(side=tk.LEFT, padx=4)
		ttk.Label(bottom, textvariable=self.status, foreground="#666").pack(side=tk.RIGHT)

	def reload(self):
		try:
			self.data = AccessData(self.root_dir)
		except OSError as e:
			messagebox.showerror("Access Resolver", f"Could not read access files from\n{self.root_dir}\n\n{e}")
			self.data = None
			return
		msg = f"{len(self.data.by_id)} accesses loaded from {self.root_dir}"
		if self.data.warnings:
			msg += f" ({len(self.data.warnings)} warnings, see console)"
			for w in self.data.warnings:
				print("warning:", w, file=sys.stderr)
		self.status.set(msg)
		self.refresh()

	def paste(self):
		try:
			self.query.set(self.clipboard_get())
		except tk.TclError:
			pass

	def detect_mode(self, text):
		if self.mode.get() != "auto":
			return self.mode.get()
		if "req_one_access" in text or "req_any" in text:
			return "any"
		if "req_access" in text or "req_all" in text:
			return "all"
		return None

	def refresh(self):
		self.tree.delete(*self.tree.get_children())
		if not self.data:
			return
		text = self.query.get().strip()
		numbers = [int(n) for n in NUMBER_RE.findall(text)]

		if numbers:
			mode = self.detect_mode(text)
			ids = list(dict.fromkeys(numbers))  # dedupe, keep order
			unknown = [n for n in ids if n not in self.data.by_id]
			prefix = {"all": "Requires ALL of", "any": "Requires ANY ONE of", None: "Resolved"}[mode]
			names = ", ".join(self._label(n) for n in ids)
			summary = f"{prefix}: {names}"
			if unknown:
				summary += f"   [{len(unknown)} unknown]"
			self.summary.set(summary)
		elif text:
			ids = self.data.search(text)
			self.summary.set(f"{len(ids)} match(es) for \"{text}\"")
		else:
			ids = sorted(self.data.by_id)
			self.summary.set("All accesses (type a number or search text above)")

		for n in ids:
			e = self.data.by_id.get(n)
			if e is None:
				self.tree.insert("", tk.END, iid=str(n), values=(n, "UNKNOWN", "No access with this id", "", "", ""), tags=("unknown",))
			else:
				self.tree.insert("", tk.END, iid=str(n), values=(n, e["define"], e["desc"], e["region"], e["type"], e["comment"]))

	def _label(self, n):
		e = self.data.by_id.get(n)
		if e is None:
			return f"{n} (unknown)"
		return e["desc"] or e["define"]

	def _selected_or_all(self):
		items = self.tree.selection() or self.tree.get_children()
		return [int(i) for i in items]

	def copy_selection(self, field):
		vals = []
		for n in self._selected_or_all():
			e = self.data.by_id.get(n)
			if e and e[field]:
				vals.append(e[field])
		self._copy(", ".join(vals))

	def copy_as_list(self):
		vals = []
		for n in self._selected_or_all():
			e = self.data.by_id.get(n)
			vals.append(e["define"] if e and e["define"] else str(n))
		self._copy(f"list({', '.join(vals)})")

	def _copy(self, text):
		if not text:
			return
		self.clipboard_clear()
		self.clipboard_append(text)
		self.status.set(f"Copied: {text[:80]}{'...' if len(text) > 80 else ''}")


def main():
	root_dir = sys.argv[1] if len(sys.argv) > 1 else default_repo_root()
	if not os.path.exists(os.path.join(root_dir, "code", "__defines", "access.dm")):
		print(f"Could not find code/__defines/access.dm under {root_dir}", file=sys.stderr)
		print("Usage: python3 tools/access_resolver.py [path/to/repo]", file=sys.stderr)
		sys.exit(1)
	App(root_dir).mainloop()


if __name__ == "__main__":
	main()
