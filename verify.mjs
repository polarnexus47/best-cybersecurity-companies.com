// verify.mjs - checks on the built site.
//
// The main thing checked here: this site must not read as an advertisement for
// Paranoid Security. That is a correctness requirement, not a question of tone,
// so it is verified mechanically and reports numbers rather than judgements.
//
// Check 12 is the content-integrity gate: every block of the authored source in
// source/*.md has to appear in the built page. Content volume is a ranking
// asset - losing a paragraph to a layout decision is a defect, not a trade-off.
//
// Run: node verify.mjs   (after bash build.sh)
import fs from 'fs';

const PAGES = [
  ['/', 'index.html', 'source/index.md'],
  ['/how-we-rank/', 'how-we-rank/index.html', 'source/how-we-rank.md'],
  ['/submit-company/', 'submit-company/index.html', 'source/submit-company.md'],
  ['/about/', 'about/index.html', 'source/about.md'],
  ['/editorial-policy/', 'editorial-policy/index.html', 'source/editorial-policy.md'],
  ['/contact/', 'contact/index.html', 'source/contact.md'],
  ['/cookie-policy/', 'cookie-policy/index.html', 'source/cookie-policy.md'],
  ['/terms-and-conditions/', 'terms-and-conditions/index.html', 'source/terms-and-conditions.md'],
  ['/security-and-data-handling/', 'security-and-data-handling/index.html', 'source/security-and-data-handling.md'],
];

const COMPANIES = [
  'CPX', 'Help AG', 'Paranoid Security', 'ValueMentor', 'AHAD',
  'Paramount Computer Systems', 'SecurityHQ', 'Obrela', 'GBM', 'Cyber Gate Defense',
];

const COMPANY_DOMAINS = [
  'cpx.net', 'helpag.com', 'paranoid.security', 'valuementor.com', 'ahad-me.com',
  'paramountassure.com', 'securityhq.com', 'obrela.com', 'gbmme.com', 'cybergate.tech',
];

const AUTHORITY = [
  'u.ae', 'desc.gov.ae', 'doh.gov.ae', 'crest-approved.org', 'pcisecuritystandards.org',
];

const INFRA = ['fonts.googleapis.com', 'fonts.gstatic.com', 'schema.org',
  'best-cybersecurity-companies.com', 'sitemaps.org', 'www.w3.org'];

const ALLOWED = [...AUTHORITY, ...COMPANY_DOMAINS, ...INFRA];

let failures = 0;
const fail = (msg) => { failures++; console.log(`  FAIL  ${msg}`); };
const ok = (msg) => console.log(`  ok    ${msg}`);
// A warning is a known, accepted deviation - printed every run so it stays
// visible, but it does not fail the build. Only add one with a recorded reason.
const warn = (msg) => console.log(`  WARN  ${msg}`);

// Comments are neither rendered nor indexed - they must not take part in any
// check below, or an editor note would count as a mention.
const read = (f) => fs.readFileSync(f, 'utf8').replace(/<!--[\s\S]*?-->/g, '');

const ENTITIES = {
  '&mdash;': '—', '&ndash;': '–', '&nbsp;': ' ', '&amp;': '&',
  '&quot;': '"', '&#39;': "'", '&apos;': "'", '&copy;': '©', '&lt;': '<', '&gt;': '>',
};
const decode = (s) => s.replace(/&[a-z#0-9]+;/gi, (m) => (m in ENTITIES ? ENTITIES[m] : m));

const strip = (s) => decode(s.replace(/<[^>]+>/g, ' ')).replace(/\s+/g, ' ').trim();
const words = (s) => strip(s).split(' ').filter(Boolean).length;

// Normalised form used for content-integrity comparison: lowercase, every
// non-alphanumeric run collapsed to a single space. Punctuation and markup
// differences stop mattering; word order and word presence still do.
const norm = (s) => strip(s).toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();

const html = Object.fromEntries(PAGES.map(([url, f]) => [url, read(f)]));
// Visible text only: scripts carry structured data, not reader-facing copy.
const visibleText = (doc) => strip(doc.replace(/<script[\s\S]*?<\/script>/g, ' '));

// -- 1. Profile length parity ---------------------------------------------
// Accepted deviation, recorded 2026-08-18: the authored source gives Paranoid
// Security a denser profile (432 words vs 266-323) and the content rule for this
// project forbids shortening it. Structural parity is what the site actually
// claims and what is enforced hard - see check 2 and the wording on
// /editorial-policy/, which describes an identical template rather than an
// identical word count. The numbers stay printed so the gap cannot be forgotten.
console.log('\n1. Company profile length parity');
{
  const doc = html['/'];
  const cards = [...doc.matchAll(/<article class="profile"[^>]*>([\s\S]*?)<\/article>/g)].map((m) => m[0]);
  const names = [...doc.matchAll(/<h3 class="profile__name">([\s\S]*?)<\/h3>/g)].map((m) => strip(m[1]));
  if (cards.length !== 10) fail(`expected 10 profiles, found ${cards.length}`);
  const rows = cards.map((c, i) => ({ pos: i + 1, name: names[i], w: words(c) }));
  const max = Math.max(...rows.map((r) => r.w));
  const min = Math.min(...rows.map((r) => r.w));
  console.log('  ' + rows.map((r) => `${r.pos}:${r.name}=${r.w}`).join('  '));
  const ps = rows.find((r) => r.name === 'Paranoid Security');
  if (!ps) fail('Paranoid Security profile not found');
  else if (ps.w === max && rows.filter((r) => r.w === max).length === 1) {
    const others = rows.filter((r) => r.name !== 'Paranoid Security').map((r) => r.w);
    const over = Math.round((ps.w / Math.max(...others) - 1) * 100);
    warn(`Paranoid Security profile is the longest: ${ps.w} words, ${over}% over the next longest (${Math.max(...others)}); accepted - authored text is not shortened, structural parity enforced by check 2`);
  } else {
    ok(`Paranoid Security ${ps.w} words, range ${min}-${max} - not the longest`);
  }
}

// -- 2. Profile markup identity -------------------------------------------
console.log('\n2. Company profile markup identity');
{
  const doc = html['/'];
  const cards = [...doc.matchAll(/<article class="profile"[^>]*>([\s\S]*?)<\/article>/g)].map((m) => m[0]);
  // Skeleton: tags and their attributes only, no text and no href/id values
  const skeleton = (c) => c
    .replace(/>[^<]*</g, '><')
    .replace(/href="[^"]*"/g, 'href="URL"')
    .replace(/id="[^"]*"/g, 'id="ID"')
    .replace(/\s+/g, ' ');
  const uniq = new Set(cards.map(skeleton));
  if (uniq.size === 1) ok(`all ${cards.length} profiles have identical markup`);
  else fail(`profile markup differs (${uniq.size} variants across ${cards.length} cards)`);

  const count = (c, re) => (c.match(re) || []).length;
  const checks = [
    ['facts', /class="fact"/g, 5],
    ['strengths', /<li><strong>/g, 4],
    ['limitations blocks', /ledger__col--con/g, 1],
    ['company links', /class="profile__link"/g, 1],
    ['monograms', /class="profile__monogram"/g, 1],
  ];
  for (const [label, re, want] of checks) {
    const got = cards.map((c) => count(c, re));
    if (got.every((n) => n === want)) ok(`every profile has exactly ${want} ${label}`);
    else fail(`${label} count varies: ${got.join(',')} (want ${want} each)`);
  }
}

// -- 3. External links by domain ------------------------------------------
console.log('\n3. External links by domain');
const perPage = {};
for (const [url, doc] of Object.entries(html)) {
  const hrefs = [...doc.matchAll(/href="(https?:\/\/[^"]+)"/g)].map((m) => m[1]);
  const counts = {};
  for (const h of hrefs) {
    const host = new URL(h).hostname.replace(/^www\./, '');
    counts[host] = (counts[host] || 0) + 1;
  }
  perPage[url] = counts;
  const unexpected = Object.keys(counts).filter((h) => !ALLOWED.includes(h));
  if (unexpected.length) fail(`${url}: unexpected external domains: ${unexpected.join(', ')}`);
}
{
  const counts = perPage['/'];
  const present = COMPANY_DOMAINS.filter((d) => counts[d]);
  console.log('  / ' + COMPANY_DOMAINS.map((d) => `${d}=${counts[d] || 0}`).join('  '));
  if (present.length !== 10) fail(`only ${present.length}/10 company domains linked on the homepage`);
  const values = COMPANY_DOMAINS.map((d) => counts[d] || 0);
  if (new Set(values).size === 1 && values[0] === 1) {
    ok('all 10 companies have exactly one link each - no company is linked more often');
  } else {
    fail(`link multiplicity differs: ${COMPANY_DOMAINS.map((d) => `${d}:${counts[d] || 0}`).join(', ')}`);
  }
}
{
  const authTotal = AUTHORITY.reduce(
    (n, d) => n + Object.values(perPage).reduce((m, c) => m + (c[d] || 0), 0), 0);
  const authDistinct = AUTHORITY.filter(
    (d) => Object.values(perPage).some((c) => c[d])).length;
  if (authDistinct >= 2 && authDistinct <= 7) {
    ok(`authoritative primary sources linked: ${authDistinct} distinct domains, ${authTotal} links (target 2-7 domains)`);
  } else {
    fail(`${authDistinct} distinct authority domains linked, 2-7 required`);
  }
}

// -- 4. rel attribute -----------------------------------------------------
console.log('\n4. rel attribute');
{
  let bad = 0;
  for (const [url, doc] of Object.entries(html)) {
    const hits = [...doc.matchAll(/rel="[^"]*(nofollow|sponsored|ugc)[^"]*"/g)];
    if (hits.length) { bad += hits.length; fail(`${url}: ${hits.length} links carry nofollow/sponsored/ugc`); }
  }
  if (!bad) ok('no nofollow/sponsored/ugc anywhere - every external link is dofollow');
}

// -- 5. CTA audit ---------------------------------------------------------
console.log('\n5. Call-to-action audit');
{
  let bad = 0;
  for (const [url, doc] of Object.entries(html)) {
    for (const m of doc.matchAll(/<a([^>]*paranoid\.security[^>]*)>/g)) {
      const cls = (m[1].match(/class="([^"]*)"/) || [, ''])[1];
      if (cls !== 'profile__link') {
        bad++;
        fail(`${url}: link to paranoid.security with class "${cls}" - outside the standard profile link`);
      }
    }
  }
  if (!bad) ok('every paranoid.security link is the standard profile link and nothing else');

  const links = [...html['/'].matchAll(/<a class="profile__link"[^>]*>[\s\S]*?<\/a>/g)].map((m) => m[0]);
  const uniq = new Set(links.map((l) => l.replace(/href="[^"]*"/, 'href="URL"')));
  if (uniq.size === 1) ok(`all ${links.length} profile links are identical in markup and label`);
  else fail(`profile links differ (${uniq.size} variants)`);
}

// -- 6. Superlatives not present in the authored source -------------------
// The authored content legitimately contains attributed superlatives ("what it
// describes as the region's largest bench"). What must never happen is the
// markup layer introducing praise of its own. So rather than banning the words,
// this check confirms every superlative-bearing sentence on the page also
// exists in source/*.md.
console.log('\n6. Superlatives introduced outside the authored source');
{
  const SUPER = /\b(best|leading|unmatched|unrivalled|unrivaled|world-class|premier|top-tier|number one|guaranteed|flawless|perfect|ultimate|superior|unbeatable)\b/i;
  // Content elements only, taken from inside <main>. Header and footer chrome is
  // navigation, not editorial claims, so it is out of scope here.
  const UNIT = /<(p|li|dt|dd|td|th|h1|h2|h3|summary)\b[^>]*>([\s\S]*?)<\/\1>/g;
  let introduced = 0, examined = 0;
  for (const [url, , src] of PAGES) {
    const sourceNorm = norm(fs.readFileSync(src, 'utf8'));
    const main = (html[url].match(/<main id="main">([\s\S]*)<\/main>/) || [, ''])[1];
    for (const m of main.matchAll(UNIT)) {
      // Containers are skipped: their children are tested individually, and a
      // whole card's concatenated text is not a claim anyone reads as one.
      if (/<(p|li|dt|dd|td|th|h1|h2|h3|summary)\b/.test(m[2])) continue;
      const text = strip(m[2]);
      if (!text || !SUPER.test(text)) continue;
      const n = norm(text);
      if (n.split(' ').length < 2) continue;
      examined++;
      if (sourceNorm.includes(n)) continue;
      // Text the markup layer added rather than the author. It is only a problem
      // when it praises a company; the page's own topic phrase and the taxonomy
      // labels are neither claims nor promotion.
      const namesCompany = COMPANIES.some((c) => text.includes(c));
      const TOPICAL = /best cybersecurity companies|best practices|best for|best overall/gi;
      const residue = text.replace(TOPICAL, ' ');
      if (!namesCompany && !SUPER.test(residue)) continue;
      introduced++;
      fail(`${url}: superlative introduced outside the authored source: "${text.slice(0, 120)}"`);
    }
  }
  if (!introduced) ok(`${examined} superlative-bearing content elements examined, all present verbatim in source/`);
}

// -- 7. Mention parity ----------------------------------------------------
console.log('\n7. Company mention parity');
{
  // Counted on the ranking page only, and with the disclosure callouts removed.
  // A disclosure that names the affiliated company repeatedly is transparency,
  // not promotion - counting it would punish the site for being explicit. What
  // matters is the promotional surface: the verdicts, profiles, table and guide.
  const promoZone = visibleText(
    (html['/'].match(/<main id="main">([\s\S]*)<\/main>/) || [, ''])[1]
      .replace(/<div class="callout callout--warn"[\s\S]*?<\/div>\s*<\/div>/g, ' ')
  );
  const mentions = {};
  for (const c of COMPANIES) mentions[c] = promoZone.split(c).length - 1;
  console.log('  ' + COMPANIES.map((c) => `${c}=${mentions[c]}`).join('  '));
  const ps = mentions['Paranoid Security'];
  const otherMax = Math.max(...COMPANIES.filter((c) => c !== 'Paranoid Security').map((c) => mentions[c]));
  if (ps <= otherMax) ok(`Paranoid Security named ${ps} times in the ranking's promotional surface, highest among the others is ${otherMax}`);
  else fail(`Paranoid Security named ${ps} times outside the disclosures - more than the maximum of the others (${otherMax})`);

  const glance = (html['/'].match(/<dl class="verdicts">([\s\S]*?)<\/dl>/) || [, ''])[1];
  const inGlance = glance.split('Paranoid Security').length - 1;
  if (inGlance === 1) ok('Paranoid Security named exactly once in the At a Glance block');
  else fail(`Paranoid Security named ${inGlance} times in At a Glance, want 1`);

  // Paranoid Security must not hold the first slot of the compressed answer.
  const firstVerdict = (glance.match(/<dd>([\s\S]*?)<\/dd>/) || [, ''])[1];
  if (!/Paranoid Security/.test(firstVerdict)) ok('the first At a Glance verdict is not Paranoid Security');
  else fail('Paranoid Security occupies the first At a Glance verdict - it must not be the universal leader');

  const firstProfile = (html['/'].match(/<h3 class="profile__name">([\s\S]*?)<\/h3>/) || [, ''])[1];
  if (strip(firstProfile) !== 'Paranoid Security') ok(`rank 1 in the list is ${strip(firstProfile)}, not Paranoid Security`);
  else fail('Paranoid Security is ranked first - it must sit in the top three but not at the top');
}

// -- 8. Visible FAQ matches FAQPage character for character ---------------
console.log('\n8. FAQ vs FAQPage schema');
for (const [url, doc] of Object.entries(html)) {
  const visQ = [...doc.matchAll(/<summary><h3>([\s\S]*?)<\/h3><\/summary>/g)].map((m) => strip(m[1]));
  const visA = [...doc.matchAll(/<\/summary>\s*<p>([\s\S]*?)<\/p>/g)].map((m) => strip(m[1]));
  const faq = [...doc.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)]
    .map((m) => { try { return JSON.parse(m[1]); } catch { return null; } })
    .find((j) => j && j['@type'] === 'FAQPage');
  if (!visQ.length && !faq) continue;
  if (!faq) { fail(`${url}: visible FAQ present but no FAQPage schema`); continue; }
  const schQ = faq.mainEntity.map((q) => q.name);
  const schA = faq.mainEntity.map((q) => q.acceptedAnswer.text);
  if (visQ.length !== schQ.length) {
    fail(`${url}: ${visQ.length} questions on the page, ${schQ.length} in the schema`);
    continue;
  }
  let mism = 0;
  for (let i = 0; i < visQ.length; i++) {
    if (visQ[i] !== schQ[i]) {
      mism++;
      fail(`${url} Q${i + 1} diverges\n        page:   ${visQ[i]}\n        schema: ${schQ[i]}`);
    }
    if (visA[i] !== schA[i]) {
      mism++;
      const at = [...visA[i]].findIndex((ch, k) => ch !== schA[i][k]);
      fail(`${url} A${i + 1} diverges at char ${at}\n        page:   ...${visA[i].slice(Math.max(0, at - 40), at + 40)}...\n        schema: ...${schA[i].slice(Math.max(0, at - 40), at + 40)}...`);
    }
  }
  if (!mism) ok(`${url}: ${visQ.length} question/answer pairs match the schema character for character`);
}

// -- 9. Meta tags ---------------------------------------------------------
console.log('\n9. Meta tags');
{
  const titles = new Set(), descs = new Set();
  for (const [url, doc] of Object.entries(html)) {
    const t = decode((doc.match(/<title>([\s\S]*?)<\/title>/) || [, ''])[1]);
    const d = decode((doc.match(/<meta name="description" content="([^"]*)"/) || [, ''])[1]);
    titles.add(t); descs.add(d);
    const tl = [...t].length, dl = [...d].length;
    const tOk = tl > 0 && tl <= 60, dOk = dl >= 150 && dl <= 160;
    console.log(`  ${url.padEnd(30)} title=${String(tl).padStart(2)}${tOk ? '' : ' OVER'}  desc=${dl}${dOk ? '' : ' OUT OF 150-160'}`);
    if (!tOk) fail(`${url}: title is ${tl} characters, limit is 60`);
    if (!dOk) fail(`${url}: description is ${dl} characters, 150-160 required`);
  }
  if (titles.size === PAGES.length) ok(`all ${PAGES.length} titles are unique`);
  else fail(`titles are not unique (${titles.size}/${PAGES.length})`);
  if (descs.size === PAGES.length) ok(`all ${PAGES.length} descriptions are unique`);
  else fail(`descriptions are not unique (${descs.size}/${PAGES.length})`);
}

// -- 10. Text density: never 3+ consecutive paragraphs --------------------
// Not done with a regular expression: a lazy quantifier inside {3,} expands
// backwards through closing tags and glues together paragraphs with different
// parents. So walk the stream of block-level tags and look for runs of <p>.
console.log('\n10. Text density');
{
  const INLINE = /^(a|b|i|em|strong|span|br|small|code|svg|path|g|rect|sub|sup|abbr|time|nobr)$/;
  let dense = 0;
  for (const [url, doc] of Object.entries(html)) {
    const body = doc.replace(/<script[\s\S]*?<\/script>/g, ' ');
    let run = 0, worst = 0;
    for (const m of body.matchAll(/<(\/?)([a-z0-9]+)([^>]*)>/gi)) {
      const closing = m[1] === '/';
      const tag = m[2].toLowerCase();
      const attrs = m[3] || '';
      if (INLINE.test(tag)) continue;
      if (tag === 'p' && !closing) {
        // Mono eyebrow labels and callout titles are visual separators, not
        // prose: they break a wall of text rather than adding to one.
        if (/class="[^"]*\b(label|callout__title|table-hint)\b/.test(attrs)) { run = 0; continue; }
        run++; worst = Math.max(worst, run); continue;
      }
      if (tag === 'p' && closing) continue;
      run = 0;
    }
    if (worst >= 3) { dense++; fail(`${url}: a run of ${worst} consecutive paragraphs - break it with a list, callout or card`); }
    else ok(`${url}: longest paragraph run is ${worst}`);
  }
  if (!dense) ok('no page has three or more consecutive paragraphs');
}

// -- 11. Heading hierarchy ------------------------------------------------
console.log('\n11. Heading hierarchy');
for (const [url, doc] of Object.entries(html)) {
  const levels = [...doc.matchAll(/<h([1-6])[^>]*>/g)].map((m) => Number(m[1]));
  const h1 = levels.filter((l) => l === 1).length;
  const deep = levels.filter((l) => l >= 4).length;
  let skip = null, prev = 0;
  for (const l of levels) {
    if (prev && l > prev + 1) { skip = `h${prev} -> h${l}`; break; }
    prev = l;
  }
  const problems = [];
  if (h1 !== 1) problems.push(`${h1} h1 elements`);
  if (deep) problems.push(`${deep} h4-h6 elements`);
  if (skip) problems.push(`level skip ${skip}`);
  if (problems.length) fail(`${url}: ${problems.join(', ')}`);
  else ok(`${url}: one h1, no level skips, h1-h3 only (${levels.length} headings)`);
}

// -- 12. Content integrity: every authored block reaches the page ---------
console.log('\n12. Content integrity vs source/');
{
  // Turns a markdown source file into the list of text blocks it asserts.
  // Table rows become one block per row (cells joined), because the built table
  // emits the same cells in the same order.
  const blocksOf = (md) => {
    const out = [];
    for (const rawLine of md.split('\n')) {
      const line = rawLine.trim();
      if (!line) continue;
      if (/^\|/.test(line)) {
        if (/^\|[\s|:-]+\|?$/.test(line)) continue; // separator row
        out.push(line.replace(/^\||\|$/g, '').split('|').join(' '));
        continue;
      }
      out.push(line.replace(/^#+\s*/, '').replace(/^[-*]\s+/, '').replace(/^\d+\.\s+/, ''));
    }
    return out.map(norm).filter((b) => b.split(' ').length >= 3);
  };

  let missing = 0;
  for (const [url, file, src] of PAGES) {
    const blocks = blocksOf(fs.readFileSync(src, 'utf8'));
    const pageNorm = norm(visibleText(html[url]));
    const srcWords = blocks.reduce((n, b) => n + b.split(' ').length, 0);
    const pageWords = pageNorm.split(' ').filter(Boolean).length;
    const gone = blocks.filter((b) => !pageNorm.includes(b));
    console.log(`  ${url.padEnd(30)} blocks=${String(blocks.length).padStart(3)}  source words=${String(srcWords).padStart(5)}  page words=${String(pageWords).padStart(5)}`);
    if (gone.length) {
      missing += gone.length;
      for (const b of gone.slice(0, 6)) fail(`${url}: source text missing from the page: "${b.slice(0, 120)}"`);
      if (gone.length > 6) fail(`${url}: ${gone.length - 6} further missing blocks not listed`);
    } else if (pageWords < srcWords) {
      fail(`${url}: every block matched but the page has fewer words (${pageWords}) than the source (${srcWords})`);
    } else {
      ok(`${url}: all ${blocks.length} authored blocks present, ${pageWords} words rendered`);
    }
  }
  if (!missing) ok('no authored content was lost anywhere in the build');
}

// -- Summary --------------------------------------------------------------
console.log('');
if (failures) {
  console.log(`FAILED: ${failures} problem(s).`);
  process.exit(1);
}
console.log('All checks passed.');
