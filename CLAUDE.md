# CLAUDE.md — CDS-Cookbook

Coding rules: CDSGuide's docs/CDS-Development-Rules.md
(https://github.com/serhatmercan/CDSGuide/blob/master/docs/CDS-Development-Rules.md);
cite rules by number.
ABAP code follows ABAPGuide's docs/ABAP-Development-Rules.md
(https://github.com/serhatmercan/ABAPGuide/blob/master/docs/ABAP-Development-Rules.md);
cite rules by number.

## Purpose and scope
- Pattern library of user-authored CDS and AMDP recipes, mainly S/4HANA
  on-premise, searched on demand. CDSGuide
  (https://github.com/serhatmercan/CDSGuide) is the structured route read
  front to back. Concepts are explained there and linked from here, not
  repeated; a recipe names only the trap it guards against.
- Keep classic `define view` and `extend view` next to `define view entity`;
  do not rewrite them into view-entity syntax for style.
- Out of scope: copied SAP source, real organisational or Customizing
  values, DCL roles (none shipped or invented), ABAP Cloud compatibility
  claims. ABAP-side technique links to ABAPGuide.
- `Standard/` holds notes on how an SAP artifact was consumed, not its DDL.

## Structure
- Folders `Standard/`, `Extension/`, `Custom/`, `AMDP/`, `Util/`; module
  subfolders use upper-case SAP abbreviations (`MM`, `BASIS`, `OG` for IS-OIL).
- Every file ends in `.abap` (CDS DDL, AMDP, ABAP or notes); only
  `Standard/ValueHelp.txt` is `.txt`.
- File name: SAP artifact name in SAP's spelling in `Standard/` and
  `Extension/`; Z object name in `Custom/ValueHelp/`; otherwise the
  mechanism or document (`Sum.abap`, `SD-Order.abap`).
- Start from the folder's `Template.abap`. Header: `====` rule, `Type`,
  `Context`, object key (`CDS`, `Extension` or `Class`), `Module`,
  `Business Object`, `----` rule, `Description`, optional sections
  (`Fields Added`, `Related CDS`, ...), closing `====`; wrap at 79 columns.
- `Standard/` notes use the key-column format of `Standard/Template.abap`;
  `Type`/`Context` default to `Standard/README.md`.
- Optional `CDSGuide` line after `Activation` (in `Standard/` notes after
  `Related CDS`, or where it would stand): the CDS rule(s) and one CDSGuide
  chapter, when the recipe avoids a trap the guide explains or is a worked
  case of a rule.
- Several objects in one file: separate with a `---` line, say "anthology"
  or "paired recipe" in `Type`, repeat annotations per block.
- New patterns get a row in the root README "Pattern Categories" table;
  value helps a `Standard/ValueHelp.txt` row (custom: `[PROJECT-LOCAL]`).

## Labels
- `Type` starts with `complete CDS`, `extension`, `table function`, `AMDP`,
  `ABAP snippet` or `reference snippet` (not activatable as shown), plus a
  qualifier in parentheses. `Context` is `reusable pattern`,
  `genericised enterprise pattern` or `SAP standard reference`.
- Exactly five lifecycle labels, shared with ABAPGuide and CDSGuide:
  `CURRENT / RECOMMENDED`, `CLASSIC BUT STILL RELEVANT`,
  `LEGACY / HISTORICAL REFERENCE`, `ABAP CLOUD / MODERN CONTEXT`,
  `VERSION-DEPENDENT`.
- Markdown: ``> **Lifecycle:** `LABEL`. <one or two sentences>`` and
  `> ⚠ **VERSION-DEPENDENT: <feature>.** <text>`. Recipe headers use the
  same wording: a `Lifecycle  : LABEL. <text>` line after `Context` and a
  `VERSION-DEPENDENT: <feature>` section. `P_` and `R_` artifacts always
  carry one; every classic `define view` and `extend view` recipe carries
  `CLASSIC BUT STILL RELEVANT`.
- Existing recipes and `Release note` blocks are aligned in the planned
  recipe pass.
- Must-read warnings are upper-case header sections (`SECURITY BOUNDARY`,
  `PRIVACY BOUNDARY - read before reusing`, `VERIFY BEFORE REUSE`).

## Code examples
- Comments: `//` in CDS DDL, `"` in ABAP; never mixed within one object.
  Markdown fences are `` ```abap ``; untagged only for plain-text trees.
- Placeholders per ABAPGuide Rule 2.6, upper case in CDS: `ZSM_I_` view,
  `ZSM_CE_` custom entity, `ZSM_XV_` extension, `ZSM_TF_` table function,
  `ZSM_SQ_` SQL view of a classic `define view` (max. 16 characters, also
  for append view names, CDSGuide Rule 2.5); ABAP-side names in lower case
  as the rule writes them, such as `zcl_zsm_` class. Append fields `ZZ_*`.
- Recipe names that do not follow Rule 2.6 are renamed in the recipe pass,
  per dependency chain in one commit; a rename never changes element aliases.
- In ABAP and AMDP code, naming per ABAPGuide Rules 2.1–2.6. Existing
  examples are migrated in the planned recipe pass; legacy-labelled
  examples keep their construct but use current naming. CDS element
  aliases keep their existing rule.
- Organisational and Customizing values stay in place as literals, marked
  `// configuration` (`-- configuration` in SQLScript); a parameter is used
  only where the recipe already has one. SAP domain-value literals are named
  as such.
- `#NOT_REQUIRED` is never presented as protection; `#CHECK` needs a DCL role.
- AMDP: restrict every client-dependent table by the client parameter;
  `APPLY_FILTER` only with a condition generated from validated ABAP input.
- Omit personal-data fields the pattern does not need, and say so.
- Fix defects in place and note the trap; keep aliases, comments and field
  order. Never leave knowingly broken syntax.

## Links
- Recipes reference other files by repo-root path as plain text
  (`AMDP/Class.abap`) under `Related CDS` or `Related`. Markdown uses
  relative links only (`[Standard/README.md](Standard/README.md)`).
- A `CDSGuide` header line gives the chapter as a path relative to
  CDSGuide's root, without a URL.
- For version questions link the ABAP Keyword Documentation:
  https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-US/index.htm
- External links are limited to official SAP documentation (help.sap.com,
  ABAP Keyword Documentation) and the sibling guides in github.com/serhatmercan.
