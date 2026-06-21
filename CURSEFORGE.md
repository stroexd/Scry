# CurseForge listing copy

Use this when filling in the CurseForge project page. The long description
is identical to [README.md](README.md) — paste that into the project's
About / Description tab. CurseForge accepts Markdown.

---

## Summary (pick one)

**Long (~200 chars):**

> Taint-safe raid gear checker for TBC Classic. Verify everyone's enchants and gem sockets without breaking manual inspect — Scry only reads the inspects you do yourself. Checklist, flags, whisper, minimap.

**Short (~115 chars):**

> Check raid enchants & gems without breaking inspect. Reads your manual inspects only — fully Anniversary-safe. TBC.

---

## Long description

Paste the contents of `README.md` (everything from the `# Scry`
heading down to the Author line). CurseForge renders Markdown headings,
tables, code fences, and links cleanly.

---

## Setup reminder (maintainer)

After creating the GitHub repo, set the `CF_API_KEY` secret from
`~/.config/curseforge/token` so the release workflow can publish. Add the
`X-Curse-Project-ID` to `Scry.toc` once the CurseForge project exists.
