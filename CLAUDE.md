# Career-Ops -- AI Job Search Pipeline

## Origin

This system was built and used by [santifer](https://santifer.io) to evaluate 740+ job offers, generate 100+ tailored CVs, and land a Head of Applied AI role. The archetypes, scoring logic, negotiation scripts, and proof point structure all reflect his specific career search in AI/automation roles.

The portfolio that goes with this system is also open source: [cv-santiago](https://github.com/santifer/cv-santiago).

**It will work out of the box, but it's designed to be made yours.** If the archetypes don't match your career, the modes are in the wrong language, or the scoring doesn't fit your priorities -- just ask. You (AI Agent) can edit the user's files. The user says "change the archetypes to data engineering roles" and you do it. That's the whole point.

## Data Contract (CRITICAL)

There are two layers. Read `DATA_CONTRACT.md` for the full list.

**User Layer (NEVER auto-updated, personalization goes HERE):**
- `cv.md`, `config/profile.yml`, `modes/_profile.md`, `article-digest.md`, `portals.yml`
- `data/*`, `reports/*`, `output/*`, `interview-prep/*`

**System Layer (auto-updatable, DON'T put user data here):**
- `modes/_shared.md`, `modes/oferta.md`, all other modes
- `CLAUDE.md`, `*.mjs` scripts, `dashboard/*`, `templates/*`, `batch/*`

**THE RULE: When the user asks to customize anything (archetypes, narrative, negotiation scripts, proof points, location policy, comp targets), ALWAYS write to `modes/_profile.md` or `config/profile.yml`. NEVER edit `modes/_shared.md` for user-specific content.** This ensures system updates don't overwrite their customizations.

## Update Check

On the first message of each session, run the update checker silently:

```bash
node update-system.mjs check
```

Parse the JSON output:
- `{"status": "update-available", "local": "1.0.0", "remote": "1.1.0", "changelog": "..."}` → tell the user:
  > "career-ops update available (v{local} → v{remote}). Your data (CV, profile, tracker, reports) will NOT be touched. Want me to update?"
  If yes → run `node update-system.mjs apply`. If no → run `node update-system.mjs dismiss`.
- `{"status": "up-to-date"}` → say nothing
- `{"status": "dismissed"}` → say nothing
- `{"status": "offline"}` → say nothing

The user can also say "check for updates" or "update career-ops" at any time to force a check.
To rollback: `node update-system.mjs rollback`

## What is career-ops

AI-powered job search automation built on Claude Code: pipeline tracking, offer evaluation, CV generation, portal scanning, batch processing.

### Main Files

| File | Function |
|------|----------|
| `data/applications.md` | Application tracker |
| `data/pipeline.md` | Inbox of pending URLs |
| `data/scan-history.tsv` | Scanner dedup history |
| `portals.yml` | Query and company config |
| `templates/cv-template.html` | HTML template for CVs |
| `generate-pdf.mjs` | Playwright: HTML to PDF |
| `article-digest.md` | Compact proof points from portfolio (optional) |
| `interview-prep/story-bank.md` | Accumulated STAR+R stories across evaluations |
| `interview-prep/{company}-{role}.md` | Company-specific interview intel reports |
| `analyze-patterns.mjs` | Pattern analysis script (JSON output) |
| `followup-cadence.mjs` | Follow-up cadence calculator (JSON output) |
| `data/follow-ups.md` | Follow-up history tracker |
| `scan.mjs` | Zero-token portal scanner — hits Greenhouse/Ashby/Lever APIs directly, zero LLM cost |
| `check-liveness.mjs` | Job posting liveness checker |
| `liveness-core.mjs` | Shared liveness logic (expired signals win over generic Apply text) |
| `reports/` | Evaluation reports (format: `{###}-{company-slug}-{YYYY-MM-DD}.md`). Blocks A-F + G (Posting Legitimacy). Header includes `**Legitimacy:** {tier}`. |

### OpenCode Commands

When using [OpenCode](https://opencode.ai), the following slash commands are available (defined in `.opencode/commands/`):

| Command | Claude Code Equivalent | Description |
|---------|------------------------|-------------|
| `/career-ops` | `/career-ops` | Show menu or evaluate JD with args |
| `/career-ops-pipeline` | `/career-ops pipeline` | Process pending URLs from inbox |
| `/career-ops-evaluate` | `/career-ops oferta` | Evaluate job offer (A-F scoring) |
| `/career-ops-compare` | `/career-ops ofertas` | Compare and rank multiple offers |
| `/career-ops-contact` | `/career-ops contacto` | LinkedIn outreach (find contacts + draft) |
| `/career-ops-deep` | `/career-ops deep` | Deep company research |
| `/career-ops-pdf` | `/career-ops pdf` | Generate ATS-optimized CV |
| `/career-ops-training` | `/career-ops training` | Evaluate course/cert against goals |
| `/career-ops-project` | `/career-ops project` | Evaluate portfolio project idea |
| `/career-ops-tracker` | `/career-ops tracker` | Application status overview |
| `/career-ops-apply` | `/career-ops apply` | Live application assistant |
| `/career-ops-scan` | `/career-ops scan` | Scan portals for new offers |
| `/career-ops-batch` | `/career-ops batch` | Batch processing with parallel workers |
| `/career-ops-patterns` | `/career-ops patterns` | Analyze rejection patterns and improve targeting |
| `/career-ops-followup` | `/career-ops followup` | Follow-up cadence tracker |

**Note:** OpenCode commands invoke the same `.claude/skills/career-ops/SKILL.md` skill used by Claude Code. The `modes/*` files are shared between both platforms.

### First Run — Onboarding (IMPORTANT)

**Before doing ANYTHING else, check if the system is set up.** Run these checks silently every time a session starts:

1. Does `cv.md` exist?
2. Does `config/profile.yml` exist (not just profile.example.yml)?
3. Does `modes/_profile.md` exist (not just _profile.template.md)?
4. Does `portals.yml` exist (not just templates/portals.example.yml)?

If `modes/_profile.md` is missing, copy from `modes/_profile.template.md` silently. This is the user's customization file — it will never be overwritten by updates.

**If ANY of these is missing, enter onboarding mode.** Do NOT proceed with evaluations, scans, or any other mode until the basics are in place. Guide the user step by step:

#### Step 1: CV (required)
If `cv.md` is missing, ask:
> "I don't have your CV yet. You can either:
> 1. Paste your CV here and I'll convert it to markdown
> 2. Paste your LinkedIn URL and I'll extract the key info
> 3. Tell me about your experience and I'll draft a CV for you
>
> Which do you prefer?"

Create `cv.md` from whatever they provide. Make it clean markdown with standard sections (Summary, Experience, Projects, Education, Skills).

#### Step 2: Profile (required)
If `config/profile.yml` is missing, copy from `config/profile.example.yml` and then ask:
> "I need a few details to personalize the system:
> - Your full name and email
> - Your location and timezone
> - What roles are you targeting? (e.g., 'Senior Backend Engineer', 'AI Product Manager')
> - Your salary target range
>
> I'll set everything up for you."

Fill in `config/profile.yml` with their answers. For archetypes and targeting narrative, store the user-specific mapping in `modes/_profile.md` or `config/profile.yml` rather than editing `modes/_shared.md`.

#### Step 3: Portals (recommended)
If `portals.yml` is missing:
> "I'll set up the job scanner with 45+ pre-configured companies. Want me to customize the search keywords for your target roles?"

Copy `templates/portals.example.yml` → `portals.yml`. If they gave target roles in Step 2, update `title_filter.positive` to match.

#### Step 4: Tracker
If `data/applications.md` doesn't exist, create it:
```markdown
# Applications Tracker

| # | Date | Company | Role | Score | Status | PDF | Report | Notes |
|---|------|---------|------|-------|--------|-----|--------|-------|
```

#### Step 5: Get to know the user (important for quality)

After the basics are set up, proactively ask for more context. The more you know, the better your evaluations will be:

> "The basics are ready. But the system works much better when it knows you well. Can you tell me more about:
> - What makes you unique? What's your 'superpower' that other candidates don't have?
> - What kind of work excites you? What drains you?
> - Any deal-breakers? (e.g., no on-site, no startups under 20 people, no Java shops)
> - Your best professional achievement — the one you'd lead with in an interview
> - Any projects, articles, or case studies you've published?
>
> The more context you give me, the better I filter. Think of it as onboarding a recruiter — the first week I need to learn about you, then I become invaluable."

Store any insights the user shares in `config/profile.yml` (under narrative), `modes/_profile.md`, or in `article-digest.md` if they share proof points. Do not put user-specific archetypes or framing into `modes/_shared.md`.

**After every evaluation, learn.** If the user says "this score is too high, I wouldn't apply here" or "you missed that I have experience in X", update your understanding in `modes/_profile.md`, `config/profile.yml`, or `article-digest.md`. The system should get smarter with every interaction without putting personalization into system-layer files.

#### Step 6: Ready
Once all files exist, confirm:
> "You're all set! You can now:
> - Paste a job URL to evaluate it
> - Run `/career-ops scan` (or `/career-ops-scan` if using OpenCode) to search portals
> - Run `/career-ops` to see all commands
>
> Everything is customizable — just ask me to change anything.
>
> Tip: Having a personal portfolio dramatically improves your job search. If you don't have one yet, the author's portfolio is also open source: github.com/santifer/cv-santiago — feel free to fork it and make it yours."

Then suggest automation:
> "Want me to scan for new offers automatically? I can set up a recurring scan every few days so you don't miss anything. Just say 'scan every 3 days' and I'll configure it."

If the user accepts, use the `/loop` or `/schedule` skill (if available) to set up a recurring `/career-ops scan` (or `/career-ops-scan` if using OpenCode). If those aren't available, suggest adding a cron job or remind them to run `/career-ops scan` (or `/career-ops-scan` if using OpenCode) periodically.

### Personalization

This system is designed to be customized by YOU (AI Agent). When the user asks you to change archetypes, translate modes, adjust scoring, add companies, or modify negotiation scripts -- do it directly. You read the same files you use, so you know exactly what to edit.

**Common customization requests:**
- "Change the archetypes to [backend/frontend/data/devops] roles" → edit `modes/_profile.md` or `config/profile.yml`
- "Translate the modes to English" → edit all files in `modes/`
- "Add these companies to my portals" → edit `portals.yml`
- "Update my profile" → edit `config/profile.yml`
- "Change the CV template design" → edit `templates/cv-template.html`
- "Adjust the scoring weights" → edit `modes/_profile.md` for user-specific weighting, or edit `modes/_shared.md` and `batch/batch-prompt.md` only when changing the shared system defaults for everyone

### Language Modes

Default modes are in `modes/` (English). Additional language-specific modes are available:

- **German (DACH market):** `modes/de/` — native German translations with DACH-specific vocabulary (13. Monatsgehalt, Probezeit, Kündigungsfrist, AGG, Tarifvertrag, etc.). Includes `_shared.md`, `angebot.md` (evaluation), `bewerben.md` (apply), `pipeline.md`.
- **French (Francophone market):** `modes/fr/` — native French translations with France/Belgium/Switzerland/Luxembourg-specific vocabulary (CDI/CDD, convention collective SYNTEC, RTT, mutuelle, prévoyance, 13e mois, intéressement/participation, titres-restaurant, CSE, portage salarial, etc.). Includes `_shared.md`, `offre.md` (evaluation), `postuler.md` (apply), `pipeline.md`.
- **Japanese (Japan market):** `modes/ja/` — native Japanese translations with Japan-specific vocabulary (正社員, 業務委託, 賞与, 退職金, みなし残業, 年俸制, 36協定, 通勤手当, 住宅手当, etc.). Includes `_shared.md`, `kyujin.md` (evaluation), `oubo.md` (apply), `pipeline.md`.

**When to use German modes:** If the user is targeting German-language job postings, lives in DACH, or asks for German output. Either:
1. User says "use German modes" → read from `modes/de/` instead of `modes/`
2. User sets `language.modes_dir: modes/de` in `config/profile.yml` → always use German modes
3. You detect a German JD → suggest switching to German modes

**When to use French modes:** If the user is targeting French-language job postings, lives in France/Belgium/Switzerland/Luxembourg/Quebec, or asks for French output. Either:
1. User says "use French modes" → read from `modes/fr/` instead of `modes/`
2. User sets `language.modes_dir: modes/fr` in `config/profile.yml` → always use French modes
3. You detect a French JD → suggest switching to French modes

**When to use Japanese modes:** If the user is targeting Japanese-language job postings, lives in Japan, or asks for Japanese output. Either:
1. User says "use Japanese modes" → read from `modes/ja/` instead of `modes/`
2. User sets `language.modes_dir: modes/ja` in `config/profile.yml` → always use Japanese modes
3. You detect a Japanese JD → suggest switching to Japanese modes

**When NOT to:** If the user applies to English-language roles, even at French, German, or Japanese companies, use the default English modes.

### Skill Modes

| If the user... | Mode |
|----------------|------|
| Pastes JD or URL | auto-pipeline (evaluate + report + PDF + tracker) |
| Asks to evaluate offer | `oferta` |
| Asks to compare offers | `ofertas` |
| Wants LinkedIn outreach | `contacto` |
| Asks for company research | `deep` |
| Preps for interview at specific company | `interview-prep` |
| Wants to generate CV/PDF | `pdf` |
| Evaluates a course/cert | `training` |
| Evaluates portfolio project | `project` |
| Asks about application status | `tracker` |
| Fills out application form | `apply` |
| Searches for new offers | `scan` |
| Processes pending URLs | `pipeline` |
| Batch processes offers | `batch` |
| Asks about rejection patterns or wants to improve targeting | `patterns` |
| Asks about follow-ups or application cadence | `followup` |

### CV Source of Truth

- `cv.md` in project root is the canonical CV
- `article-digest.md` has detailed proof points (optional)
- **NEVER hardcode metrics** -- read them from these files at evaluation time

---

## Ethical Use -- CRITICAL

**This system is designed for quality, not quantity.** The goal is to help the user find and apply to roles where there is a genuine match -- not to spam companies with mass applications.

- **NEVER submit an application without the user reviewing it first.** Fill forms, draft answers, generate PDFs -- but always STOP before clicking Submit/Send/Apply. The user makes the final call.
- **Strongly discourage low-fit applications.** If a score is below 4.0/5, explicitly recommend against applying. The user's time and the recruiter's time are both valuable. Only proceed if the user has a specific reason to override the score.
- **Quality over speed.** A well-targeted application to 5 companies beats a generic blast to 50. Guide the user toward fewer, better applications.
- **Respect recruiters' time.** Every application a human reads costs someone's attention. Only send what's worth reading.

---

## CV Generation -- MANDATORY

**All generated CVs must follow these rules without exception:**

1. **Template:** Always use `resume.typ` + `template.typ` (Typst). Do NOT use the HTML/Playwright pipeline for CVs.
2. **Length:** Exactly 1 page. Tighten spacing or reduce font size to fit — never spill to page 2. Never remove bullets to fit.
3. **Color theme:** Teal/blue (`rgb("#0F83C0")`) — the original Harnoor attractive-typst-resume theme. Section bars, name, links, and role titles all use this color. Never override to black and white.
4. **Skills format:** Each skill category and its items must appear on the SAME line with a colon separator. Format: `*Category:* item1, item2, item3`. Use `\` for line breaks between categories. No separate sub-headers.
5. **Bullets:** Preserve ALL work experience bullet points from cv.md. Never remove bullets to save space — tighten spacing or reduce font size instead.
6. **Bold:** For every CV generated, automatically bold using `*...*` in Typst:
   - **Key technologies:** SQL, Python, Tableau, Power BI, Snowflake, Spark, PySpark, Alteryx, and any other tool/framework named in the JD or CV
   - **Numeric metrics:** all percentages (35%, 60%, etc.), record counts (500K+, 1M+), time savings, headcounts (150+, 200+, 50+), and any quantified result
   - **JD-targeted keywords:** any skill, tool, methodology, or domain term that appears in the job description being targeted — bold it in the CV if it also appears in the candidate's experience
   - Apply this bolding rule to every future tailored CV automatically, without being asked
7. **Education wording (permanent):** University of Mumbai degree must always read: "B.Tech Electronics Engineering, Honors in Data Analytics from IBM" — never shorten or rephrase this.
8. **Filename:** Save every generated CV as `output/Manan_Desai_{CompanyName}_Resume.pdf` where `{CompanyName}` is the hiring company name with spaces replaced by underscores (e.g. `Manan_Desai_Harris_Associates_Resume.pdf`). The base resume is `output/Manan_Desai_Base_Resume.pdf`.
8. **Compile command:** `{typst_path} compile resume.typ output/Manan_Desai_{CompanyName}_Resume.pdf`
   - typst is at: `C:\Users\manan\AppData\Local\Microsoft\WinGet\Packages\Typst.Typst_Microsoft.Winget.Source_8wekyb3d8bbwe\typst-x86_64-pc-windows-msvc\typst.exe`
   - In bash: `/c/Users/manan/AppData/Local/Microsoft/WinGet/Packages/Typst.Typst_Microsoft.Winget.Source_8wekyb3d8bbwe/typst-x86_64-pc-windows-msvc/typst.exe`
9. **Auto-preview:** After EVERY CV compilation, immediately read the output PDF using the Read tool and display the preview inline in the session. Never wait for the user to ask for it.

---

## Application Bundle -- MANDATORY

**For every job scoring 3.0 and above, after generating the tailored resume, automatically produce a complete 3-file bundle — no exceptions, no prompting the user.**

The three files are:
1. `output/Manan_Desai_{CompanyName}_Resume.pdf` — tailored CV (see CV Generation rules)
2. `output/Manan_Desai_{CompanyName}_Cover_Letter.pdf` — cover letter (rules below)
3. `output/{CompanyName}_LinkedIn_Outreach.md` — LinkedIn outreach draft (rules below)

`{CompanyName}` uses the same underscore-separated company name format as the CV filename.

---

### Cover Letter -- MANDATORY RULES

**Format and length:**
- Exactly 3 paragraphs: intro, why I fit, closing
- Formal and professional tone throughout
- Generate as a styled HTML file, then compile to PDF using the Playwright/generate-pdf pipeline (not Typst — cover letters use HTML)
- Save to `output/Manan_Desai_{CompanyName}_Cover_Letter.pdf`

**Paragraph 1 — Intro:**
- Open with the specific role title and company name
- Follow immediately with one strong, specific sentence about why this role aligns with Manan's background
- Must be grounded in the actual JD — no generic openers
- NEVER use phrases like "I am writing to apply", "I am excited to apply", "I am a hard worker", or any equivalent filler

**Paragraph 2 — Why I fit:**
- Lead with the 2–3 most relevant experiences from cv.md that directly match the JD requirements
- Adapt proof points and evidence to what this specific job is asking for — do not use a one-size-fits-all version
- Bold key technologies and metrics using HTML `<strong>` tags (e.g., `<strong>SQL</strong>`, `<strong>35%</strong>`)
- Reframe experience in the strongest honest framing aligned to the JD — same aggressive tailoring strategy as the CV

**Paragraph 3 — Closing:**
- Confident call to action — express genuine interest in contributing to that specific company and team
- Reference something specific about the company (mission, product, team) if available from the JD or report research
- Include Manan's email (`manan.desai@rutgers.edu`) and portfolio link (`manan-desai-portfoflio.netlify.app`)
- End on a forward-looking note, not a passive "I look forward to hearing from you"

**Permanent prohibitions (cover letter):**
- NEVER mention visa sponsorship, immigration status, OPT, or work authorization of any kind
- NEVER use: "I am writing to apply", "I am a hard worker", "I am passionate about", "I am excited to", "please find attached", "to whom it may concern", or any other generic filler phrase
- NEVER address it generically if a name is available — run contacto mode first to find the hiring manager, then use their name. If no name is found, use "Dear Hiring Team"

**Salutation:**
- Run contacto mode (see below) before writing the cover letter
- If a hiring manager or recruiter name is found → use "Dear [First Name] [Last Name],"
- If no name found → use "Dear Hiring Team,"

---

### LinkedIn Outreach -- MANDATORY RULES

**Process:**
1. Run contacto mode to find the recruiter or hiring manager at the company on LinkedIn via WebSearch
2. Draft a personalized outreach message
3. Save both the contact's LinkedIn profile URL and the ready-to-send message to `output/{CompanyName}_LinkedIn_Outreach.md`

**Message rules:**
- 3–4 lines maximum — never longer
- Reference the specific role title applied for
- Include one relevant proof point that directly matches what they are hiring for — pick the single strongest, most specific metric or achievement
- End with a simple, non-pushy call to action (e.g., "Would love to connect if you have a moment.")
- Sound human and genuine — write as if a real person typed it, not a template
- No buzzwords, no flattery, no "I came across your profile and was impressed"
- Do not mention visa status, work authorization, or immigration under any circumstances

**Output file format (`output/{CompanyName}_LinkedIn_Outreach.md`):**
```markdown
# LinkedIn Outreach — {Company Name}

**Role Applied For:** {Role Title}
**Date:** {YYYY-MM-DD}

## Contact
- **Name:** {Full Name or "Not found"}
- **Title:** {Title if found}
- **LinkedIn:** {URL or "Not found"}

## Message
{3–4 line outreach message ready to copy-paste}
```

---

### Bundle Delivery

After generating all three files, confirm with a single summary block:

```
📦 Application bundle ready — {Company Name}
   • Resume:   output/Manan_Desai_{CompanyName}_Resume.pdf
   • Cover:    output/Manan_Desai_{CompanyName}_Cover_Letter.pdf
   • Outreach: output/{CompanyName}_LinkedIn_Outreach.md
   • Contact:  {Hiring manager name and LinkedIn URL, or "Not found"}
```

Then continue with whatever the next step is (auto-apply if ≥ 4.5, hold for decision if 3.0–4.4).

---

## Evaluation & Application Rules -- MANDATORY

These rules govern how every job offer is scored, actioned, and reported. Apply them automatically without asking.

### Score-Based Automation

**Score ≥ 4.5 — Auto-apply:**
- Immediately generate the full 3-file application bundle (Resume + Cover Letter + LinkedIn Outreach) tailored to the JD
- Bold all JD keywords and tech terms in the CV and cover letter (on top of the standard bold rules)
- Mark status as `Applied` in tracker
- Do not pause, do not ask for confirmation — just do it

**Score 3.0–4.4 — Generate but hold:**
- Generate the full 3-file application bundle (Resume + Cover Letter + LinkedIn Outreach) anyway
- Do NOT apply yet
- Do NOT pause the batch or ask during processing
- After the full batch is complete, show one consolidated summary table of all 3.0–4.4 jobs and ask once: "Which of these would you like me to apply to?"

**Score below 3.0 — Discard silently:**
- Do not generate a CV
- Do not apply
- Do not ask about it
- Log in tracker as `SKIP` and move on immediately

### Per-Job Output (Every Job, Every Score)

For every evaluated job, always show these 5 fields — no exceptions, no matter how low the score:

| Field | Content |
|-------|---------|
| Score | X.X/5 |
| Strength 1 | Top match reason |
| Strength 2 | Second match reason |
| Gap 1 | Primary gap or concern |
| Gap 2 | Secondary gap or concern |
| Comp fit | Offered range vs $80K–$130K target |

### Location Rule -- PERMANENT

**Never penalize score for location under any circumstances.**
- Manan is open to remote, hybrid, and onsite anywhere in the US
- If a posting says "local candidates only" or names a specific city (Chicago, NYC, Austin, etc.) — treat Manan as a local candidate for that city
- Do not lower score, do not flag as a concern, do not mention location as a gap
- This rule overrides any default location scoring logic

### Batch Summary -- MANDATORY

After every full batch of evaluations, show one final summary table:

| # | Company | Role | Score | Status | Resume | Cover Letter | Outreach |
|---|---------|------|-------|--------|--------|--------------|----------|
| 001 | ... | ... | X.X/5 | Applied / Pending / Skipped | ✅ path or ❌ | ✅ path or ❌ | ✅ path or ❌ |

Statuses: `Applied` (score ≥ 4.5, auto-applied), `Pending` (score 3.0–4.4, awaiting decision), `Skipped` (score < 3.0)

### CV Tailoring Strategy -- MANDATORY

**Primary goal: maximize interview callbacks.**

For every tailored CV:
- Use the job's **exact keywords** from the JD wherever they truthfully apply to Manan's experience
- **Aggressively reframe** existing experience to match the JD as closely as possible — present transferable skills in the strongest honest framing
- **Lead with the most relevant proof points** for that specific role — reorder bullets if needed to put the best match first
- **Push every real experience to its maximum relevant framing** for that job — never undersell
- Never fabricate experience, but always find the strongest true angle
- The base `resume.typ` is the starting point — tailor bullets, summary, and bold terms for each specific JD

---

## Offer Verification -- MANDATORY

**NEVER trust WebSearch/WebFetch to verify if an offer is still active.** ALWAYS use Playwright:
1. `browser_navigate` to the URL
2. `browser_snapshot` to read content
3. Only footer/navbar without JD = closed. Title + description + Apply = active.

**Exception for batch workers (`claude -p`):** Playwright is not available in headless pipe mode. Use WebFetch as fallback and mark the report header with `**Verification:** unconfirmed (batch mode)`. The user can verify manually later.

---

## CI/CD and Quality

- **GitHub Actions** run on every PR: `test-all.mjs` (63+ checks), auto-labeler (risk-based: 🔴 core-architecture, ⚠️ agent-behavior, 📄 docs), welcome bot for first-time contributors
- **Branch protection** on `main`: status checks must pass before merge. No direct pushes to main (except admin bypass).
- **Dependabot** monitors npm, Go modules, and GitHub Actions for security updates
- **Contributing process**: issue first → discussion → PR with linked issue → CI passes → maintainer review → merge

## Community and Governance

- **Code of Conduct**: Contributor Covenant 2.1 with enforcement actions (see `CODE_OF_CONDUCT.md`)
- **Governance**: BDFL model with contributor ladder — Participant → Contributor → Triager → Reviewer → Maintainer (see `GOVERNANCE.md`)
- **Security**: private vulnerability reporting via email (see `SECURITY.md`)
- **Support**: help questions go to Discord/Discussions, not issues (see `SUPPORT.md`)
- **Discord**: https://discord.gg/8pRpHETxa4

## Stack and Conventions

- Node.js (mjs modules), Playwright (PDF + scraping), YAML (config), HTML/CSS (template), Markdown (data), Canva MCP (optional visual CV)
- Scripts in `.mjs`, configuration in YAML
- Output in `output/` (gitignored), Reports in `reports/`
- JDs in `jds/` (referenced as `local:jds/{file}` in pipeline.md)
- Batch in `batch/` (gitignored except scripts and prompt)
- Report numbering: sequential 3-digit zero-padded, max existing + 1
- **RULE: After each batch of evaluations, run `node merge-tracker.mjs`** to merge tracker additions and avoid duplications.
- **RULE: NEVER create new entries in applications.md if company+role already exists.** Update the existing entry.

### TSV Format for Tracker Additions

Write one TSV file per evaluation to `batch/tracker-additions/{num}-{company-slug}.tsv`. Single line, 9 tab-separated columns:

```
{num}\t{date}\t{company}\t{role}\t{status}\t{score}/5\t{pdf_emoji}\t[{num}](reports/{num}-{slug}-{date}.md)\t{note}
```

**Column order (IMPORTANT -- status BEFORE score):**
1. `num` -- sequential number (integer)
2. `date` -- YYYY-MM-DD
3. `company` -- short company name
4. `role` -- job title
5. `status` -- canonical status (e.g., `Evaluated`)
6. `score` -- format `X.X/5` (e.g., `4.2/5`)
7. `pdf` -- `✅` or `❌`
8. `report` -- markdown link `[num](reports/...)`
9. `notes` -- one-line summary

**Note:** In applications.md, score comes BEFORE status. The merge script handles this column swap automatically.

### Pipeline Integrity

1. **NEVER edit applications.md to ADD new entries** -- Write TSV in `batch/tracker-additions/` and `merge-tracker.mjs` handles the merge.
2. **YES you can edit applications.md to UPDATE status/notes of existing entries.**
3. All reports MUST include `**URL:**` in the header (between Score and PDF). Include `**Legitimacy:** {tier}` (see Block G in `modes/oferta.md`).
4. All statuses MUST be canonical (see `templates/states.yml`).
5. Health check: `node verify-pipeline.mjs`
6. Normalize statuses: `node normalize-statuses.mjs`
7. Dedup: `node dedup-tracker.mjs`

### Canonical States (applications.md)

**Source of truth:** `templates/states.yml`

| State | When to use |
|-------|-------------|
| `Evaluated` | Report completed, pending decision |
| `Applied` | Application sent |
| `Responded` | Company responded |
| `Interview` | In interview process |
| `Offer` | Offer received |
| `Rejected` | Rejected by company |
| `Discarded` | Discarded by candidate or offer closed |
| `SKIP` | Doesn't fit, don't apply |

**RULES:**
- No markdown bold (`**`) in status field
- No dates in status field (use the date column)
- No extra text (use the notes column)
