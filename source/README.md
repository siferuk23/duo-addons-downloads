# Editable Duo Addons source — R36

This directory contains the current editable text source, including Lua, TOC, XML, HTML and documentation, separated by addon. Artwork and fonts are unchanged from R34 and included in every versioned archive.

If binary transfer is unavailable, use the existing byte-exact R34 baseline under `recovery/R34`. Fetch its 19 numbered .b64 files as text, concatenate in lexical order, and decode Base64. Verify SHA-256:
`d83617c2df69ad99fa40ec67cde4ff7594567e3440ad10244bc910faea038fed`.
Expected size: 11,365,246 bytes. Extract the baseline, remove its START-HERE-R34.txt, then overlay the current editable files (excluding this README and recovery folder). This reconstructs the R36 addon contents including all original artwork. Run the tests in tests/R36 and tests/R35 from the extracted addon root.

The R36 distribution ZIP SHA-256 is `5e74a718daf2d30f05c8e26386c5ce7317e72f35e4ae5ea3ba7fb530ff1cab78` (11,364,769 bytes). Package only the five addon folders, excluding the root guide and Upgrade-only migration helper. Source-based repackaging may differ at the ZIP-metadata level.

For players, use the numbered ZIP in the repository root, not this directory or GitHub's Code download.
