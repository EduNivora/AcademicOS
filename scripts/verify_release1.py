#!/usr/bin/env python3
"""
EduNivora — AcademicOS Release 1 Local Static Verification Suite.
Checks:
  R1. Package & relative Dart imports resolve to existing files
  R2. Balanced Dart delimiters (), {}, [] using string/comment-aware lexer
  R3. Zero green hex colors (HSL H in [80..165], S >= 0.25) and zero Colors.green/teal
  R4. Zero Backup/Restore UI strings or symbols in active lib/
  R5. Zero hardcoded API keys or secrets in lib/
  R6. Zero references to retired workspace_hub_tab.dart
  R7. Strict Settings <-> Assistant architectural isolation (0 cross-imports)
  R8. Official asset assets/branding/edunivora_app_icon.png exists and is declared
"""

import argparse
import colorsys
import os
import re
import sys


def iter_dart_files(root_dir):
    for dirpath, _, filenames in os.walk(root_dir):
        for fn in sorted(filenames):
            if fn.endswith('.dart'):
                yield os.path.join(dirpath, fn)


def check_delimiters(path):
    with open(path, 'r', encoding='utf-8') as f:
        src = f.read()
    stack = []
    pairs = {'(': ')', '{': '}', '[': ']'}
    closers = {')': '(', '}': '{', ']': '['}
    i = 0
    n = len(src)
    line = 1
    in_line_comment = False
    block_depth = 0
    in_str = None  # "'", '"', "'''", '"""'
    raw_str = False
    interp_stack = []

    while i < n:
        ch = src[i]
        nxt = src[i + 1] if i + 1 < n else ''
        tri = src[i:i + 3]

        if ch == '\n':
            if in_str is not None and len(in_str) == 1:
                return f"{path}:{line}: unterminated single-line string literal"
            line += 1
            in_line_comment = False
            i += 1
            continue

        if in_line_comment:
            i += 1
            continue

        if block_depth > 0:
            if ch == '/' and nxt == '*':
                block_depth += 1
                i += 2
            elif ch == '*' and nxt == '/':
                block_depth -= 1
                i += 2
            else:
                i += 1
            continue

        if in_str is not None:
            if not raw_str and ch == '\\':
                i += 2
                continue
            if not raw_str and ch == '$' and nxt == '{':
                interp_stack.append((in_str, raw_str, len(stack)))
                in_str = None
                raw_str = False
                stack.append(('{', line))
                i += 2
                continue
            if len(in_str) == 3 and tri == in_str:
                in_str = None
                raw_str = False
                i += 3
                continue
            if len(in_str) == 1 and ch == in_str:
                in_str = None
                raw_str = False
                i += 1
                continue
            i += 1
            continue

        # Normal code state
        if ch == '/' and nxt == '/':
            in_line_comment = True
            i += 2
            continue
        if ch == '/' and nxt == '*':
            block_depth = 1
            i += 2
            continue
        if ch == 'r' and nxt in ("'", '"'):
            raw_str = True
            if src[i + 1:i + 4] in ("'''", '"""'):
                in_str = src[i + 1:i + 4]
                i += 4
            else:
                in_str = nxt
                i += 2
            continue
        if tri in ("'''", '"""'):
            in_str = tri
            raw_str = False
            i += 3
            continue
        if ch in ("'", '"'):
            in_str = ch
            raw_str = False
            i += 1
            continue

        if ch in pairs:
            stack.append((ch, line))
        elif ch in closers:
            if not stack or stack[-1][0] != closers[ch]:
                return f"{path}:{line}: unexpected '{ch}'"
            stack.pop()
            if ch == '}' and interp_stack and len(stack) == interp_stack[-1][2]:
                in_str, raw_str, _ = interp_stack.pop()
        i += 1

    if stack:
        tok, ln = stack[-1]
        return f"{path}:{ln}: unclosed '{tok}'"
    return None


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--repo-root', required=True)
    parser.add_argument('--strict', action='store_true')
    args = parser.parse_args()

    repo = os.path.abspath(args.repo_root)
    lib_dir = os.path.join(repo, 'lib')
    test_dir = os.path.join(repo, 'test')
    pubspec_path = os.path.join(repo, 'pubspec.yaml')

    with open(pubspec_path, 'r', encoding='utf-8') as f:
        pubspec = f.read()
    m_name = re.search(r'^name:\s*([a-zA-Z0-9_]+)', pubspec, re.M)
    pkg_name = m_name.group(1) if m_name else 'academic_os'

    errors = []

    # R8: Official brand icon exists and is declared
    icon_rel = 'assets/branding/edunivora_app_icon.png'
    if not os.path.isfile(os.path.join(repo, icon_rel)):
        errors.append(f"R8: Missing official brand icon {icon_rel}")
    if icon_rel not in pubspec:
        errors.append(f"R8: {icon_rel} not declared in pubspec.yaml")

    # R1 & R2: Imports & Balanced delimiters
    imp_re = re.compile(r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''')
    hex_re = re.compile(r'Color\(\s*0x([0-9a-fA-F]{8})\s*\)')
    named_green = re.compile(r'\bColors\.(green|greenAccent|lightGreen|lightGreenAccent|lime|limeAccent|teal|tealAccent)\b')
    backup_re = re.compile(r'\b(backup|restore|export_db|import_db|google_drive_backup)\b|نسخ احتياطي|استعادة النسخة', re.I)
    secret_re = re.compile(r'(AIza[0-9A-Za-z_-]{35}|sk-[A-Za-z0-9]{20,})')
    double_const_re = re.compile(r'\bconst\s+const\b')
    escaped_var_re = re.compile(r"'\\\$[a-zA-Z_]")

    scan_dirs = [lib_dir] + ([test_dir] if os.path.isdir(test_dir) else [])
    total_files = 0

    for base in scan_dirs:
        is_lib = (base == lib_dir)
        for path in iter_dart_files(base):
            total_files += 1
            rel = os.path.relpath(path, repo)

            delim_err = check_delimiters(path)
            if delim_err:
                errors.append(f"R2: {delim_err}")

            with open(path, 'r', encoding='utf-8') as f:
                lines = f.readlines()

            for idx, line in enumerate(lines, 1):
                stripped = line.strip()
                if stripped.startswith('//'):
                    continue

                if double_const_re.search(line):
                    errors.append(f"SYNTAX: {rel}:{idx}: duplicate const keyword")
                if escaped_var_re.search(line):
                    errors.append(f"R9: {rel}:{idx}: suspicious escaped variable in string -> {stripped[:80]}")

                # R1: imports
                m_imp = imp_re.match(line)
                if m_imp:
                    uri = m_imp.group(1)
                    if uri.startswith(f'package:{pkg_name}/'):
                        target = os.path.join(lib_dir, uri[len(f'package:{pkg_name}/'):])
                        if not os.path.isfile(target):
                            errors.append(f"R1: {rel}:{idx}: missing package import {uri}")
                    elif not uri.startswith(('dart:', 'package:')):
                        target = os.path.normpath(os.path.join(os.path.dirname(path), uri))
                        if not os.path.isfile(target):
                            errors.append(f"R1: {rel}:{idx}: missing relative import {uri}")

                if is_lib:
                    # R3: zero green
                    if named_green.search(line):
                        errors.append(f"R3: {rel}:{idx}: forbidden green color constant -> {stripped[:80]}")
                    for hm in hex_re.finditer(line):
                        hx = hm.group(1)
                        r = int(hx[2:4], 16) / 255.0
                        g = int(hx[4:6], 16) / 255.0
                        b = int(hx[6:8], 16) / 255.0
                        h, l, s = colorsys.rgb_to_hls(r, g, b)
                        deg = h * 360.0
                        if 80.0 <= deg <= 165.0 and s >= 0.25 and 0.12 <= l <= 0.90:
                            errors.append(f"R3: {rel}:{idx}: forbidden green hex 0x{hx} (H={deg:.0f})")

                    # R4: zero backup/restore
                    if backup_re.search(line):
                        errors.append(f"R4: {rel}:{idx}: backup/restore reference -> {stripped[:80]}")

                    # R5: zero hardcoded secrets
                    if secret_re.search(line):
                        errors.append(f"R5: {rel}:{idx}: hardcoded API secret pattern detected")

                    # R6: zero retired workspace_hub_tab
                    if 'workspace_hub_tab' in line or 'WorkspaceHubTab' in line:
                        errors.append(f"R6: {rel}:{idx}: retired WorkspaceHubTab reference")

                    # R7: Settings <-> AI strict isolation
                    if rel.startswith('lib/presentation/settings/') and ('ai_assistant' in line or 'academic_assistant' in line):
                        errors.append(f"R7: {rel}:{idx}: Settings must not import Assistant")
                    if rel.startswith('lib/presentation/ai_assistant/') and 'settings_screen' in line:
                        errors.append(f"R7: {rel}:{idx}: Assistant must not import Settings")

    print(f"Scanned {total_files} Dart files in {repo}")
    if errors:
        print(f"FAIL: {len(errors)} violation(s) found:")
        for e in errors:
            print("  -", e)
        sys.exit(1)
    else:
        print("PASS: All Release 1 static verification gates (R1-R8) passed with 0 violations.")
        sys.exit(0)


if __name__ == '__main__':
    main()
