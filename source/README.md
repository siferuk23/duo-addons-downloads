# Editable Duo Addons source

This directory contains the complete editable text source from R34, including Lua, TOC, XML, HTML and documentation, separated by addon. Artwork and fonts are already included in the versioned release archive. The recovery parts under `recovery/R34` hold a byte-exact copy of that archive so tools that cannot transfer a large binary can recover it in small pieces.

Reassemble the archive by fetching the 19 numbered .b64 files as text, concatenating in lexical order, and decoding Base64. Verify SHA-256:
`d83617c2df69ad99fa40ec67cde4ff7594567e3440ad10244bc910faea038fed`.
Expected size: 11,365,246 bytes. Once extracted, overlay the current source files (excluding this README and recovery folder) as needed. Keep the artwork intact. Run the tests in tests/R34 from the extracted addon root before publishing.

For players, use the versioned ZIP in the repository root, not this directory or the GitHub Code download.
