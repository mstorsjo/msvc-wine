#!/usr/bin/env bash
#
# Copyright (c) 2026 Steve Hill
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

. "${0%/*}/test.sh"

fixinclude=$(realpath "${TESTS}../fixinclude")

mkdir -p include

# A text file with CRLF line endings and mixed case includes: it should be
# lowercased and converted to LF line endings.
printf '#include <Windows.h>\r\n#include "Sub\\Foo.H"\r\nint X;\r\n' > include/text.h
printf '#include <windows.h>\n#include "sub/foo.h"\nint X;\n' > expected-text.h

# UTF-16 files (as found in atlmfc/include) must be left byte for byte
# untouched, for both byte orders. The line based rewrite would strip the CR
# and LF bytes and append a LF, corrupting them (e.g. leaving an odd number of
# bytes).
printf '\xff\xfe#\0i\0n\0c\0l\0u\0d\0e\0 \0<\0A\0.\0H\0>\0\r\0\n\0' > include/utf16le.rc
printf '\xfe\xff\0#\0i\0n\0c\0l\0u\0d\0e\0 \0<\0A\0.\0H\0>\0\r\0\n' > include/utf16be.rc
cp include/utf16le.rc expected-utf16le.rc
cp include/utf16be.rc expected-utf16be.rc

# Files shorter than a BOM must not cause problems.
: > include/empty.h
printf 'x' > include/onebyte.h
printf 'x\n' > expected-onebyte.h

EXEC "" "$fixinclude" include

EXEC "" cmp include/text.h expected-text.h
EXEC "" cmp include/utf16le.rc expected-utf16le.rc
EXEC "" cmp include/utf16be.rc expected-utf16be.rc
EXEC "" test ! -s include/empty.h
EXEC "" cmp include/onebyte.h expected-onebyte.h
# No temporary files may be left behind.
EXEC "" test -z "$(ls include | grep '\.out$')"

EXIT
