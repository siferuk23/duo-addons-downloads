# Editable Duo Addons source — R35

This directory contains the current editable text source, including Lua, TOC, XML, HTML and documentation, separated by addon. Artwork and fonts are unchanged from R34 and included in every versioned archive.

If binary transfer is unavailable, use the existing byte-exact R34 baseline under `recovery/R34`. Fetch its 19 numbered .b64 files as text, concatenate in lexical order, and decode Base64. Verify SHA-256:
`d83617c2df69ad99fa40ec67cde4ff7594567e3440ad10244bc910faea038fed`.
Expected size: 11,365,246 bytes. Extract the baseline, remove its START-HERE-R34.txt, then overlay the current editable files (excluding this README and recovery folder). This reconstructs the R35 addon contents including all original artwork. Run the tests in tests/R35 from the extracted addon root.

The R35 distribution ZIP SHA-256 is `8d5067b4702fcc1fd2992f30b32ad17b75aa1bf336dcf11f6b955a95f3240b2e` (11,367,456 bytes). Source-based repackaging may differ at the ZIP-metadata level.

For players, use the numbered ZIP in the repository root, not this directory or GitHub's Code download.
