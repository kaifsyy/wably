import re
import sys

header = sys.argv[1]
output = sys.argv[2]

# Zig keywords that cannot be used as bare identifiers.
ZIG_KEYWORDS = {
    "addrspace",
    "align",
    "allowzero",
    "and",
    "anyframe",
    "anytype",
    "asm",
    "async",
    "await",
    "break",
    "callconv",
    "catch",
    "comptime",
    "const",
    "continue",
    "defer",
    "else",
    "enum",
    "errdefer",
    "error",
    "export",
    "extern",
    "fn",
    "for",
    "if",
    "inline",
    "noalias",
    "noinline",
    "nosuspend",
    "opaque",
    "or",
    "orelse",
    "packed",
    "pub",
    "resume",
    "return",
    "struct",
    "suspend",
    "switch",
    "test",
    "threadlocal",
    "try",
    "union",
    "unreachable",
    "usingnamespace",
    "var",
    "volatile",
    "while",
}

# Names where a nicer public API name is preferable.
RENAMES = {
    "BackSpace": "backspace",
    "Return": "enter",
    "KP_Enter": "keypad_enter",
    "Escape": "escape",
    "Space": "space",
}

# Parse XKB_KEY_<name> <numeric value>.
# XKB documents that the first mnemonic for a value is canonical and
# subsequent names are aliases.
pattern = re.compile(
    r"^\s*#define\s+XKB_KEY_([A-Za-z0-9_]+)\s+"
    r"(0x[0-9A-Fa-f]+|[0-9]+)\b"
)

entries = []

with open(header, "r", encoding="utf-8") as f:
    for line in f:
        match = pattern.match(line)
        if match:
            name, value = match.groups()
            entries.append((name, value))


def zig_name(name: str) -> str:
    renamed = RENAMES.get(name)

    if renamed is not None:
        return renamed

    result = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name)
    result = result.replace("-", "_").replace(".", "_")

    if result[0].isdigit():
        result = "x" + result

    if result in ZIG_KEYWORDS:
        result += "_"

    return result


# Keep only the canonical XKB name for each keysym value.
# Also make sure snake_case conversion doesn't create duplicate identifiers.
seen_values = set()
seen_names = set()
unique_entries = []

for xkb_name, value in entries:
    name = zig_name(xkb_name)
    numeric_value = int(value, 0)

    if numeric_value in seen_values:
        continue

    if name in seen_names:
        continue

    seen_values.add(numeric_value)
    seen_names.add(name)
    unique_entries.append((name, value))


with open(output, "w", encoding="utf-8") as out:
    out.write("// Generated from xkbcommon-keysyms.h. DO NOT EDIT.\n\n")
    out.write("pub const Key = enum(u32) {\n")

    for name, value in unique_entries:
        out.write(f"    {name} = {value},\n")

    out.write("\n")
    out.write("    _,\n")
    out.write("};\n")
