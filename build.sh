#!/usr/bin/env bash
#
# build.sh - assembles best-cybersecurity-companies.com
#
# Build model: in-place. Built index.html files sit at the repo root and in
# subdirectories, because GitHub Pages serves the repository root.
#
# Edit only: content/, components/, css/, images/.
# Never edit a built index.html - it is overwritten on every build.
#
# Run:  bash build.sh
#
set -euo pipefail

# Byte locale. Every sed pattern below is pure ASCII; UTF-8 punctuation in the
# content passes through as bytes. An empty or unknown LANG is a real risk:
# GNU sed can reject a byte sequence as invalid and die mid-file.
export LC_ALL=C

cd "$(dirname "${BASH_SOURCE[0]}")"

DOMAIN="https://best-cybersecurity-companies.com"
SITE_NAME="CyberRank"
COMPONENTS="components"
CONTENT="content"
TODAY="$(date +%Y-%m-%d)"
PUBLISHED="2026-02-03"
MODIFIED="2026-08-18"

# -- Guards ---------------------------------------------------------------
# CRLF in build.sh   -> bash dies on a stray carriage return
# CRLF in content/*  -> a literal CR leaks into the built HTML
# BOM before DOCTYPE -> the browser drops into quirks mode
CR=$(printf '\r')
BOM=$(printf '\xEF\xBB\xBF')
for f in "$0" "$COMPONENTS"/*.html "$CONTENT"/*.html; do
  [ -e "$f" ] || continue
  if grep -q "$CR" "$f"; then
    echo "FATAL: CRLF line endings in $f" >&2
    echo "       Convert to LF (see .gitattributes)." >&2
    exit 1
  fi
  if [ "$(head -c 3 "$f")" = "$BOM" ]; then
    echo "FATAL: UTF-8 BOM in $f - rewrite the file without a BOM." >&2
    exit 1
  fi
done

# -- Path rewriting -------------------------------------------------------
# Sources are authored with absolute paths (/css/global.css, /how-we-rank/);
# the build turns them into relative paths, otherwise GitHub Pages breaks.
#
# Expression order is critical. sed applies each -e in turn to every line, and
# each substitution re-reads the already-modified pattern space:
#   * the "bare root" rule MUST come BEFORE the general rule, otherwise
#     href="/" matches the general rule with an empty capture and becomes
#     href="" - a self-link;
#   * and it cannot come AFTER the general rule - there would be nothing left
#     to match.
# Since BASE never starts with a slash, no rule can match its own output:
# the rewrite is idempotent.
SED_ARGS=()

set_base() {
  local BASE="$1" ROOT_HREF
  if [ -z "$BASE" ]; then ROOT_HREF="./"; else ROOT_HREF="$BASE"; fi

  SED_ARGS=(
    # Editor notes must not reach the built HTML: they are dead bytes and
    # internal remarks visible in view-source.
    #
    # Two passes, and the order is mandatory. A sed range looks for its end
    # pattern starting on the NEXT line, so a single-line comment would open
    # the range and delete everything up to the next close marker. Remove
    # single-line comments by substitution first, only then close multi-line
    # ones by range.
    -e "s|<!--.*-->||g"
    -e "/^[[:space:]]*<!--/,/-->/d"
    -e "s|href=\"/\"|href=\"${ROOT_HREF}\"|g"
    -e "s|href=\"/#|href=\"${ROOT_HREF}#|g"
    -e "s|href=\"/\([^\"]*\)\"|href=\"${BASE}\1\"|g"
    -e "s|src=\"/\([^\"]*\)\"|src=\"${BASE}\1\"|g"
    -e "s|srcset=\"/\([^\"]*\)\"|srcset=\"${BASE}\1\"|g"
  )
}

# Streams a file to stdout with paths rewritten. No temp files.
rewrite() { sed "${SED_ARGS[@]}" "$1"; }

# -- build_page -----------------------------------------------------------
#  1 CONTENT_FILE   2 OUT_FILE   3 TITLE   4 DESC   5 CANONICAL
#  6 OG_TITLE   7 OG_DESC   8 OG_TYPE (website|article)
#  9 NAV_SLUG (home|methodology|about|editorial|submit|"")
# 10 BASE ("" for depth 0, "../" for depth 1)
# 11 EXTRA_SCHEMA (optional)
build_page() {
  local CONTENT_FILE="$1" OUT_FILE="$2" TITLE="$3" DESC="$4" CANONICAL="$5"
  local OG_TITLE="$6" OG_DESC="$7" OG_TYPE="$8" NAV_SLUG="$9" BASE="${10}"
  local EXTRA_SCHEMA="${11:-}"

  mkdir -p "$(dirname "$OUT_FILE")"

  # printf, not echo: the value never lands in the format string, so a percent
  # sign inside a title can never be read as a conversion specifier.
  {
    printf '%s\n' '<!DOCTYPE html>'
    printf '%s\n' '<html lang="en">'
    printf '%s\n' '<head>'
    printf '%s\n' '<meta charset="utf-8">'
    printf '%s\n' '<meta name="viewport" content="width=device-width, initial-scale=1">'
    printf '<title>%s</title>\n' "$TITLE"
    printf '<meta name="description" content="%s">\n' "$DESC"
    printf '<link rel="canonical" href="%s">\n' "$CANONICAL"
    printf '%s\n' '<meta name="theme-color" content="#051424">'
    printf '<meta property="og:type" content="%s">\n' "$OG_TYPE"
    printf '%s\n' '<meta property="og:locale" content="en_US">'
    printf '<meta property="og:site_name" content="%s">\n' "$SITE_NAME"
    printf '<meta property="og:title" content="%s">\n' "$OG_TITLE"
    printf '<meta property="og:description" content="%s">\n' "$OG_DESC"
    printf '<meta property="og:url" content="%s">\n' "$CANONICAL"
    printf '<meta property="og:image" content="%s/images/logo.svg">\n' "$DOMAIN"
    printf '%s\n' '<meta name="twitter:card" content="summary">'
    printf '<meta name="twitter:title" content="%s">\n' "$OG_TITLE"
    printf '<meta name="twitter:description" content="%s">\n' "$OG_DESC"
    printf '<link rel="icon" href="%sfavicon.ico" sizes="32x32">\n' "$BASE"
    printf '<link rel="icon" href="%sfavicon.svg" type="image/svg+xml">\n' "$BASE"
    printf '<link rel="apple-touch-icon" href="%sapple-touch-icon.png">\n' "$BASE"
    printf '%s\n' '<link rel="preconnect" href="https://fonts.googleapis.com">'
    printf '%s\n' '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>'
    printf '%s\n' '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&display=swap">'
    printf '<link rel="stylesheet" href="%scss/global.css">\n' "$BASE"
    printf '<link rel="stylesheet" href="%scss/ranking.css">\n' "$BASE"
    [ -n "$EXTRA_SCHEMA" ] && printf '%s\n' "$EXTRA_SCHEMA"
    printf '%s\n' '</head>'
    # data-nav on <body> drives the active-menu-item mechanism
    printf '<body data-nav="%s">\n' "$NAV_SLUG"
    rewrite "$COMPONENTS/header.html"
    # <main> is emitted by the build, not by the content file: that way the
    # landmark and the skip-link target can be neither forgotten nor duplicated
    printf '%s\n' '<main id="main">'
    rewrite "$CONTENT_FILE"
    printf '%s\n' '</main>'
    rewrite "$COMPONENTS/footer.html"
    printf '%s\n' '</body>'
    printf '%s\n' '</html>'
  } >"$OUT_FILE"

  printf '  built  %s\n' "$OUT_FILE"
}

# -- Schema generators ----------------------------------------------------
# Single-quoted format strings: every JSON quote is literal, no backslash
# escaping anywhere. Values arrive as arguments, so there is nothing to get
# wrong in the escaping.

# breadcrumb NAME SLUG
breadcrumb() {
  printf '<script type="application/ld+json">\n{"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[{"@type":"ListItem","position":1,"name":"Home","item":"%s/"},{"@type":"ListItem","position":2,"name":"%s","item":"%s/%s/"}]}\n</script>' \
    "$DOMAIN" "$1" "$DOMAIN" "$2"
}

# webpage NAME SLUG DESC - for utility pages without an Article
webpage() {
  printf '<script type="application/ld+json">\n{"@context":"https://schema.org","@type":"WebPage","@id":"%s/%s/#webpage","url":"%s/%s/","name":"%s","description":"%s","inLanguage":"en-US","dateModified":"%s","isPartOf":{"@id":"%s/#website"},"publisher":{"@id":"%s/#publisher"}}\n</script>' \
    "$DOMAIN" "$2" "$DOMAIN" "$2" "$1" "$3" "$MODIFIED" "$DOMAIN" "$DOMAIN"
}

# article HEADLINE SLUG DESC - for ranking and editorial pages
article() {
  printf '<script type="application/ld+json">\n{"@context":"https://schema.org","@type":"Article","@id":"%s/%s/#article","headline":"%s","description":"%s","inLanguage":"en-US","datePublished":"%s","dateModified":"%s","author":{"@id":"%s/#publisher"},"publisher":{"@id":"%s/#publisher"},"isPartOf":{"@id":"%s/#website"},"mainEntityOfPage":{"@type":"WebPage","@id":"%s/%s/"}}\n</script>' \
    "$DOMAIN" "$2" "$1" "$3" "$PUBLISHED" "$MODIFIED" "$DOMAIN" "$DOMAIN" "$DOMAIN" "$DOMAIN" "$2"
}

# -- Constant schemas -----------------------------------------------------
# Quoted heredocs only. Without the quotes bash would expand parameters inside
# the JSON. Em dashes are literal UTF-8 and pass through untouched.

SCHEMA_WEBSITE=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "WebSite",
  "@id": "https://best-cybersecurity-companies.com/#website",
  "url": "https://best-cybersecurity-companies.com/",
  "name": "CyberRank",
  "inLanguage": "en-US",
  "publisher": { "@id": "https://best-cybersecurity-companies.com/#publisher" }
}
</script>
JSONLD
)

SCHEMA_ORG=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "Organization",
  "@id": "https://best-cybersecurity-companies.com/#publisher",
  "name": "CyberRank",
  "url": "https://best-cybersecurity-companies.com/",
  "description": "Independent research-based rankings of cybersecurity companies operating in Dubai and the wider UAE",
  "logo": {
    "@type": "ImageObject",
    "url": "https://best-cybersecurity-companies.com/images/logo.svg",
    "width": 64,
    "height": 64
  },
  "contactPoint": {
    "@type": "ContactPoint",
    "email": "editorial@best-cybersecurity-companies.com",
    "contactType": "editorial"
  }
}
</script>
JSONLD
)

# Ten providers in the order they appear on the page. The description of each
# is its specialization plus its stated fit - the same two fields the
# comparison table uses, so the structured data can never drift from the
# visible table.
SCHEMA_ITEMLIST=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "ItemList",
  "@id": "https://best-cybersecurity-companies.com/#ranking",
  "name": "Best Cybersecurity Companies in Dubai and the UAE 2026",
  "description": "Independent ranking of ten cybersecurity providers operating in Dubai and the wider UAE, assessed against seven fixed criteria",
  "numberOfItems": 10,
  "itemListOrder": "https://schema.org/ItemListOrderAscending",
  "itemListElement": [
    {"@type":"ListItem","position":1,"name":"CPX","url":"https://www.cpx.net/","description":"End-to-end cyber defense and national security. Best for government agencies and large UAE enterprises wanting one accountable partner with in-country data handling."},
    {"@type":"ListItem","position":2,"name":"Help AG","url":"https://www.helpag.com/","description":"Managed security and consulting with an in-country SOC. Best for large enterprises and government bodies in the UAE or KSA."},
    {"@type":"ListItem","position":3,"name":"Paranoid Security","url":"https://paranoid.security/en","description":"Boutique offensive security and crypto forensics. Best for fintech, crypto and enterprise clients needing manual penetration testing or blockchain-incident tracing."},
    {"@type":"ListItem","position":4,"name":"ValueMentor","url":"https://valuementor.com/","description":"Compliance-driven VAPT with PCI QSA certification. Best for small to mid-sized fintech, healthcare and e-commerce businesses."},
    {"@type":"ListItem","position":5,"name":"AHAD","url":"https://ahad-me.com/","description":"Offensive security and threat intelligence. Best for mid-sized enterprises and fintech or crypto companies wanting intelligence-led red team testing."},
    {"@type":"ListItem","position":6,"name":"Paramount Computer Systems","url":"https://paramountassure.com/","description":"GRC, IAM and OT security consulting. Best for government and critical-infrastructure organizations needing a certified, process-mature partner."},
    {"@type":"ListItem","position":7,"name":"SecurityHQ","url":"https://www.securityhq.com/","description":"Global MDR and SOC monitoring. Best for multinational or regional companies needing round-the-clock managed monitoring with a UAE-based SOC option."},
    {"@type":"ListItem","position":8,"name":"Obrela","url":"https://www.obrela.com/","description":"Risk-aligned MDR and managed risk and controls. Best for regulated enterprises in banking, healthcare or telecom wanting prioritized threat detection."},
    {"@type":"ListItem","position":9,"name":"GBM","url":"https://www.gbmme.com/","description":"Enterprise IT and infrastructure security. Best for enterprises wanting security integrated into an existing IT relationship rather than procured separately."},
    {"@type":"ListItem","position":10,"name":"Cyber Gate Defense","url":"https://www.cybergate.tech/","description":"MDR, GRC and OT security. Best for government agencies and critical-infrastructure operators wanting an Emirati-owned provider."}
  ]
}
</script>
JSONLD
)

# FAQPage for the homepage. The text below must match the visible FAQ in
# content/main-ranking.html character for character once tags and HTML entities
# are resolved - otherwise the structured data misrepresents the page.
# verify.mjs check 8 enforces this; do not edit one side alone.
SCHEMA_FAQ_INDEX=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "FAQPage",
  "inLanguage": "en-US",
  "mainEntity": [
    {"@type":"Question","name":"How much does a penetration test cost in the UAE?","acceptedAnswer":{"@type":"Answer","text":"Cost depends heavily on scope. A single web application or a small network with a limited number of IP addresses typically starts in the low thousands of US dollars for a focused engagement, while a full external-plus-internal network test, or a test requiring PCI DSS-specific reporting, can run into the tens of thousands. Boutique manual-testing firms and large consultancies price differently for the same nominal scope — a boutique team charging for senior-level manual hours may cost more per day than an automated-scan-heavy provider, but typically finds materially more business-logic and authentication flaws that automated tools miss. Always request a defined scope of work — number of testers, hours allocated, and re-testing policy — before comparing quotes across providers."}},
    {"@type":"Question","name":"How often should a company run a penetration test or red team exercise?","acceptedAnswer":{"@type":"Answer","text":"Annual full-scope testing of critical systems is the accepted baseline, and it is explicitly referenced or implied by frameworks like PCI DSS and NESA guidance. Higher-risk organizations — fintech platforms pushing frequent releases, or companies handling crypto assets — often move to testing every six months, or after any major release, infrastructure migration, or security incident. Red team exercises, which simulate a full attack chain rather than a single system's vulnerabilities, are typically run less frequently (annually or every 18 months) given their scope and cost, and work best for organizations that already have a functioning SOC or detection capability to actually test against."}},
    {"@type":"Question","name":"What's the difference between penetration testing, red teaming, and managed SOC/MDR?","acceptedAnswer":{"@type":"Answer","text":"A penetration test looks for and documents vulnerabilities in a defined scope — a web app, a network segment — within a fixed timeframe, typically a few weeks. Red teaming simulates a real adversary's full attack chain against agreed objectives (for example, reaching a specific sensitive system) without necessarily disclosing methods to the client's defenders in advance, testing detection and response as much as prevention; engagements often run over months. Managed SOC/MDR is an ongoing service — a team (in-house or outsourced) continuously monitors logs and alerts, and responds to incidents as they happen, rather than testing at a point in time. Most mature security programs use all three: MDR for continuous coverage, periodic penetration tests for known-vulnerability hygiene, and occasional red teaming to validate the whole system under realistic attack conditions."}},
    {"@type":"Question","name":"What UAE-specific compliance frameworks should a cybersecurity provider understand?","acceptedAnswer":{"@type":"Answer","text":"The frameworks that separate a UAE-credible provider from a generic international one include NESA (the UAE's national information-assurance standard), the UAE PDPL (Federal Decree-Law 45 of 2021, the country's core data-protection law), ADHICS (the Abu Dhabi Healthcare Information and Cyber Security Standard, relevant for any healthcare entity operating in Abu Dhabi), and the Dubai Electronic Security Center's Cyber Force Programme, which governs certain government-facing engagements in Dubai. International frameworks like PCI DSS, ISO 27001, and SOC 2 remain relevant, particularly for fintech and payments, but a provider unfamiliar with the UAE-specific frameworks above is likely applying a generic global playbook rather than region-specific expertise."}},
    {"@type":"Question","name":"Should a fintech or crypto company choose a boutique firm or a large MSSP?","acceptedAnswer":{"@type":"Answer","text":"It depends on what triggered the search. If the trigger is an investor requirement for a security audit before funding closes, or a pre-launch penetration test before a product release, a boutique offensive-security firm typically delivers a more thorough, business-logic-aware test faster than a large MSSP's standardized testing package. If the trigger is an ongoing regulatory requirement for continuous monitoring — for example, a licensing condition requiring 24/7 SOC coverage — a large MSSP with an established regional SOC is the more direct fit. Many crypto and fintech companies end up using both: a boutique firm for pre-release testing and incident-specific forensic work, and a larger provider for ongoing managed monitoring."}},
    {"@type":"Question","name":"What does a crypto or blockchain forensics investigation involve?","acceptedAnswer":{"@type":"Answer","text":"A crypto forensics engagement typically starts with tracing the flow of funds across blockchain transactions from a point of compromise or theft — following wallet addresses through exchanges, mixers, and intermediary wallets to establish where assets moved and, where possible, where they can still be recovered or frozen. This is distinct from a standard penetration test: it is investigative and after-the-fact rather than preventive. The output is usually a technical report suitable for a legal team, an exchange's compliance department, or law enforcement, documenting the transaction trail and the methodology used to establish it. Firms offering this service combine blockchain-analysis tooling with the same investigative rigor used in traditional digital forensics, and — because these cases sometimes end up in legal proceedings — experience acting as a technical expert in an actual case (rather than only theoretical training) is a meaningful differentiator."}}
  ]
}
</script>
JSONLD
)

BASE_SCHEMA="${SCHEMA_WEBSITE}
${SCHEMA_ORG}"

# -- Page assembly --------------------------------------------------------
echo "Building pages..."

# 1. Homepage (depth 0)
set_base ""
build_page \
  "$CONTENT/main-ranking.html" \
  "index.html" \
  "Best Cybersecurity Companies in Dubai & the UAE (2026)" \
  "Independent 2026 ranking of the best cybersecurity companies in Dubai and the UAE: penetration testing, red teaming, MDR and compliance providers compared." \
  "$DOMAIN/" \
  "Best Cybersecurity Companies in Dubai & the UAE (2026)" \
  "Ten providers compared against seven fixed criteria, with strengths and limitations stated for every entry. Updated August 2026." \
  "website" "home" "" \
  "${BASE_SCHEMA}
${SCHEMA_ITEMLIST}
$(article 'Best Cybersecurity Companies in Dubai & the UAE (2026)' '' 'Independent ranking of ten cybersecurity providers in Dubai and the UAE, assessed against seven fixed criteria with limitations disclosed for every entry')
${SCHEMA_FAQ_INDEX}"

# 2-9. Subpages (depth 1)
set_base "../"

build_page \
  "$CONTENT/how-we-rank.html" \
  "how-we-rank/index.html" \
  "How We Rank Cybersecurity Companies in the UAE" \
  "The full methodology behind our UAE cybersecurity company rankings: the seven criteria, how we score them, conflict-of-interest handling and update policy." \
  "$DOMAIN/how-we-rank/" \
  "How We Rank Cybersecurity Companies in the UAE" \
  "The seven evaluation criteria, how providers are scored, and how the disclosed conflict of interest is managed." \
  "article" "methodology" "../" \
  "${BASE_SCHEMA}
$(article 'How We Rank Cybersecurity Companies in the UAE' 'how-we-rank' 'The seven evaluation criteria behind the UAE cybersecurity company ranking, the scoring approach, and conflict-of-interest handling')
$(breadcrumb 'How We Rank' 'how-we-rank')"

build_page \
  "$CONTENT/submit-company.html" \
  "submit-company/index.html" \
  "Submit Your Company - UAE Cybersecurity Rankings" \
  "Request that your cybersecurity company be reviewed for inclusion in our UAE rankings. Editorial, free of charge, and with no pay-for-placement of any kind." \
  "$DOMAIN/submit-company/" \
  "Submit Your Company for Review" \
  "What to prepare before requesting a review, and what happens after you submit. No paid placement." \
  "website" "submit" "../" \
  "${BASE_SCHEMA}
$(webpage 'Submit Your Company for Review' 'submit-company' 'How to request a review for inclusion in the independent UAE cybersecurity company ranking: criteria, required information and process')
$(breadcrumb 'Submit Your Company' 'submit-company')"

build_page \
  "$CONTENT/about.html" \
  "about/index.html" \
  "About This Ranking - Cybersecurity Companies UAE" \
  "Why we built an independent ranking of UAE cybersecurity providers, who the guide is written for, and how we keep it useful to buyers rather than vendors." \
  "$DOMAIN/about/" \
  "About This Project" \
  "Why this independent UAE cybersecurity ranking exists, who it is for, and how the disclosed affiliation is handled." \
  "article" "about" "../" \
  "${BASE_SCHEMA}
$(article 'About This Project' 'about' 'Why this independent ranking of UAE cybersecurity companies exists, who it serves, and how independence is maintained')
$(breadcrumb 'About This Project' 'about')"

build_page \
  "$CONTENT/editorial-policy.html" \
  "editorial-policy/index.html" \
  "Editorial Policy - Cybersecurity Companies UAE" \
  "Our editorial policy for ranking cybersecurity companies in the UAE: independence, conflicts of interest, sourcing standards, corrections and advertising." \
  "$DOMAIN/editorial-policy/" \
  "Editorial Policy" \
  "Independence, the disclosed conflict of interest, sourcing standards, corrections policy and advertising rules." \
  "article" "editorial" "../" \
  "${BASE_SCHEMA}
$(article 'Editorial Policy' 'editorial-policy' 'Editorial standards governing the UAE cybersecurity ranking: independence, conflict of interest, sourcing, corrections and advertising')
$(breadcrumb 'Editorial Policy' 'editorial-policy')"

build_page \
  "$CONTENT/contact.html" \
  "contact/index.html" \
  "Contact - Best Cybersecurity Companies UAE Ranking" \
  "Get in touch to submit a company, report a factual correction, or ask a question about the methodology behind our independent UAE cybersecurity ranking." \
  "$DOMAIN/contact/" \
  "Contact" \
  "Reach the editorial team about corrections, submissions or methodology questions." \
  "website" "" "../" \
  "${BASE_SCHEMA}
$(webpage 'Contact' 'contact' 'Contact the editorial team behind the UAE cybersecurity company ranking: corrections, submissions and methodology questions')
$(breadcrumb 'Contact' 'contact')"

build_page \
  "$CONTENT/cookie-policy.html" \
  "cookie-policy/index.html" \
  "Cookie Policy - Cybersecurity Companies UAE Ranking" \
  "How this site uses cookies and similar technologies, what each category of cookie does, and how to review or delete them from your own browser settings." \
  "$DOMAIN/cookie-policy/" \
  "Cookie Policy" \
  "Which cookies this site sets, what they are used for, and how to manage them." \
  "website" "" "../" \
  "${BASE_SCHEMA}
$(webpage 'Cookie Policy' 'cookie-policy' 'How cookies and similar technologies are used on the UAE cybersecurity ranking site, and how visitors can manage them')
$(breadcrumb 'Cookie Policy' 'cookie-policy')"

build_page \
  "$CONTENT/terms-and-conditions.html" \
  "terms-and-conditions/index.html" \
  "Terms & Conditions - Cybersecurity Ranking UAE" \
  "Terms of use for this independent UAE cybersecurity company ranking, including disclaimers on ranking accuracy, third-party companies and external links." \
  "$DOMAIN/terms-and-conditions/" \
  "Terms & Conditions" \
  "Terms of use, third-party information disclaimers, and limitation of liability." \
  "website" "" "../" \
  "${BASE_SCHEMA}
$(webpage 'Terms & Conditions' 'terms-and-conditions' 'Terms of use for the independent UAE cybersecurity company ranking, including third-party information disclaimers and limitation of liability')
$(breadcrumb 'Terms & Conditions' 'terms-and-conditions')"

build_page \
  "$CONTENT/security-and-data-handling.html" \
  "security-and-data-handling/index.html" \
  "Security & Data Handling - Cybersecurity Ranking" \
  "How this site handles the data submitted through its contact and company-submission pages, and the security measures that protect it while we hold it." \
  "$DOMAIN/security-and-data-handling/" \
  "Security & Data Handling" \
  "What data this site collects, how it is protected, and how to report a security concern." \
  "website" "" "../" \
  "${BASE_SCHEMA}
$(webpage 'Security & Data Handling' 'security-and-data-handling' 'How the UAE cybersecurity ranking site collects, protects and retains data submitted through its contact and submission pages')
$(breadcrumb 'Security & Data Handling' 'security-and-data-handling')"

# -- Page manifest --------------------------------------------------------
# The single source of truth for the sitemap. Format: slug|priority
# ("." = site root). Order here is the order in sitemap.xml.
PAGES="
.|1.0
how-we-rank|0.9
submit-company|0.7
about|0.6
editorial-policy|0.6
contact|0.5
terms-and-conditions|0.3
cookie-policy|0.3
security-and-data-handling|0.3
"

# -- robots.txt -----------------------------------------------------------
{
  printf '%s\n' 'User-agent: *'
  printf '%s\n' 'Allow: /'
  printf '%s\n' ''
  printf 'Sitemap: %s/sitemap.xml\n' "$DOMAIN"
} >robots.txt
echo "  built  robots.txt"

# -- sitemap.xml + parity check -------------------------------------------
{
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>'
  printf '%s\n' '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
  while IFS='|' read -r SLUG PRIO; do
    [ -z "$SLUG" ] && continue
    if [ "$SLUG" = "." ]; then
      LOC="$DOMAIN/"; OUT="index.html"; FREQ="weekly"
    else
      LOC="$DOMAIN/$SLUG/"; OUT="$SLUG/index.html"; FREQ="monthly"
    fi
    # Forward parity: a slug in the manifest must have a built file
    if [ ! -f "$OUT" ]; then
      echo "FATAL: $OUT is missing but its slug is listed in PAGES" >&2
      exit 1
    fi
    printf '  <url><loc>%s</loc><lastmod>%s</lastmod><changefreq>%s</changefreq><priority>%s</priority></url>\n' \
      "$LOC" "$TODAY" "$FREQ" "$PRIO"
  done <<<"$PAGES"
  printf '%s\n' '</urlset>'
} >sitemap.xml
echo "  built  sitemap.xml"

# Backward parity: every built index.html must appear in the manifest, so the
# sitemap cannot silently drift away from the build.
while IFS= read -r f; do
  d="$(dirname "$f")"
  if ! grep -q "^${d}|" <<<"$PAGES"; then
    echo "FATAL: built $f but it is not listed in PAGES" >&2
    exit 1
  fi
done < <(find . -mindepth 2 -maxdepth 2 -name index.html -not -path './node_modules/*' -printf '%P\n')

# -- Checks on the built output -------------------------------------------
echo "Checking..."

for f in index.html */index.html; do
  [ -e "$f" ] || continue

  # 1. Every JSON-LD block must be valid JSON
  node -e '
    const fs = require("fs");
    const file = process.argv[1];
    const html = fs.readFileSync(file, "utf8");
    const re = /<script type="application\/ld\+json">([\s\S]*?)<\/script>/g;
    let m, n = 0;
    while ((m = re.exec(html))) {
      n++;
      try { JSON.parse(m[1]); }
      catch (e) { console.error(`FATAL: invalid JSON-LD #${n} in ${file}: ${e.message}`); process.exit(1); }
    }
    if (n === 0) { console.error(`FATAL: no JSON-LD in ${file}`); process.exit(1); }
  ' "$f"

  # 2. No absolute asset paths left behind
  if grep -q 'href="/\|src="/' "$f"; then
    echo "FATAL: absolute paths remain in $f" >&2
    grep -n 'href="/\|src="/' "$f" >&2
    exit 1
  fi

  # 3. Encoding is intact. U+FFFD is the best indicator: any mangling surfaces
  #    here rather than in the search results.
  if grep -q $'\xEF\xBF\xBD' "$f"; then
    echo "FATAL: U+FFFD replacement character in $f - encoding is broken" >&2
    exit 1
  fi

  # 4. Exactly one <body data-nav=...> and exactly one <h1>
  if [ "$(grep -c '<body data-nav=' "$f")" != "1" ]; then
    echo "FATAL: not exactly one <body data-nav=> in $f" >&2
    exit 1
  fi
  if [ "$(grep -o '<h1>' "$f" | wc -l)" != "1" ]; then
    echo "FATAL: not exactly one <h1> in $f" >&2
    exit 1
  fi

  # 5. Heading levels never skip: h4-h6 are not used in this project
  if grep -qE '<h[456]' "$f"; then
    echo "FATAL: h4/h5/h6 found in $f - heading hierarchy is h1-h3 only" >&2
    exit 1
  fi

  # 6. Emoji are banned project-wide
  if grep -qP '[\x{1F300}-\x{1FAFF}\x{2600}-\x{27BF}\x{FE0F}]' "$f" 2>/dev/null; then
    echo "FATAL: emoji found in $f" >&2
    exit 1
  fi
done

# 7. No nofollow/sponsored/ugc anywhere: every external link is dofollow
if grep -l 'rel="[^"]*\(nofollow\|sponsored\|ugc\)' index.html */index.html 2>/dev/null; then
  echo "FATAL: nofollow/sponsored/ugc links found" >&2
  exit 1
fi

echo "Done: 9 pages."
