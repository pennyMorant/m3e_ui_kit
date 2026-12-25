"""Vendor Google's Kotlin material-color-utilities into the KMP kit.

Changes only: package prefix, internal visibility of top-level declarations,
and the handful of JVM-only calls Kotlin Multiplatform common code lacks.
utils/KmpCompat.kt is the kit's own and is not touched.

Usage, from this repository's root, with a checkout of
github.com/material-foundation/material-color-utilities at <mcu-checkout>:

    python3 tools/vendor_mcu.py <mcu-checkout>/kotlin \
        kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu <mcu-commit>

Then regenerate the goldens, from kmp/:

    ./gradlew :m3e-uikit:testAndroidHostTest -Pm3e.updateGoldens --rerun

(when the schemes changed, that run fails although it rewrote the goldens:
the golden tests in it check the ones compiled before; run it again), and
bring the Flutter kit's Dart translation (flutter/lib/src/color/mcu/) in
step until its tests pass.
"""
import os, re, sys
if len(sys.argv) != 4:
    sys.exit(__doc__)
src, dst, commit = sys.argv[1], sys.argv[2], sys.argv[3]
PKGS = ['blend', 'contrast', 'dislike', 'dynamiccolor', 'hct', 'palettes', 'scheme', 'temperature', 'utils']
SKIP = {'utils/StringUtils.kt', 'palettes/CorePalettes.kt'}
PREFIX = 'com.m3e.uikit.color.mcu'
TOP = re.compile(r'^(?:(?:open|abstract|sealed|data|enum|const|inline|value|fun)\s+)*(?:class|object|interface|fun|val|var|typealias)\b')
total = 0
for pkg in PKGS:
    for name in sorted(os.listdir(os.path.join(src, pkg))):
        rel = f'{pkg}/{name}'
        if not name.endswith('.kt') or rel in SKIP:
            continue
        text = open(os.path.join(src, rel)).read()
        # Packages and imports.
        text = re.sub(r'^package (\w+)$', lambda m: f'package {PREFIX}.{m.group(1)}', text, flags=re.M)
        text = re.sub(r'^import (static )?(%s)\.' % '|'.join(PKGS), lambda m: f'import {PREFIX}.{m.group(2)}.', text, flags=re.M)
        # Top-level declarations become internal.
        lines = text.split('\n')
        for i, line in enumerate(lines):
            if TOP.match(line) and not line.startswith(('internal ', 'private ')):
                lines[i] = 'internal ' + line
        text = '\n'.join(lines)
        # JVM-only calls -> common Kotlin. Annotations for Java callers go.
        text = re.sub(r'^[ \t]*@JvmStatic\n', '', text, flags=re.M)
        text = re.sub(r'^[ \t]*@SuppressWarnings\([^)]*\)\n', '', text, flags=re.M)
        text = text.replace('Math.toRadians(', 'toRadians(').replace('Math.toDegrees(', 'toDegrees(')
        text = text.replace('Math.max(', 'kotlin.math.max(')
        for imp in ['import java.util.ArrayList\n', 'import java.util.HashMap\n', 'import java.util.LinkedHashMap\n',
                    'import java.util.Collections\n', 'import java.text.DecimalFormat\n', 'import java.util.Locale\n']:
            text = text.replace(imp, '')
        text = text.replace('Collections.unmodifiableList(hcts)', 'hcts.toList()')
        text = text.replace('platform.name.lowercase(Locale.ENGLISH)', 'platform.name.lowercase()')
        text = text.replace('DecimalFormat("0.0").format(contrastLevel)', 'formatOneDecimal(contrastLevel)')
        if 'toRadians(' in text or 'toDegrees(' in text:
            text = re.sub(r'^(package .*\n)', r'\1\nimport %s.utils.toDegrees\nimport %s.utils.toRadians\n' % (PREFIX, PREFIX), text, count=1, flags=re.M)
        if 'formatOneDecimal(' in text:
            text = re.sub(r'^(package .*\n)', r'\1\nimport %s.utils.formatOneDecimal\n' % PREFIX, text, count=1, flags=re.M)
        # Header: say what was changed.
        text = text.replace(' * limitations under the License.\n */',
            ' * limitations under the License.\n *\n'
            f' * Modified for m3e_ui_kit: vendored from material-color-utilities\n'
            f' * {commit[:12]} (kotlin/{rel}); package moved under {PREFIX},\n'
            ' * top-level declarations made internal, JVM-only calls replaced for\n'
            ' * Kotlin Multiplatform (see utils/KmpCompat.kt).\n */', 1)
        os.makedirs(os.path.join(dst, pkg), exist_ok=True)
        open(os.path.join(dst, rel), 'w').write(text)
        total += text.count('\n')
print('lines written', total)
