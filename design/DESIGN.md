# EenieMeenie – Approved UI/UX Design (source of truth)

Approved on Nov 24, 2026. **Build every screen to match these mockups.** Do not invent
layouts or copy. If something is not covered here, ask instead of guessing.

- `screens/*.png` – each approved screen rendered at 2× (412 dp wide phone frame).
- `mockups/*.html` – the HTML source of each screen. Open these for exact text, sizes,
  colours, radii and spacing (all styles are inline).
- Text in the mockups that comes from data (option names, scores, "What stood out"
  sentences, helper lines) is produced in the app by `lib/logic/` – use the logic, not
  hard-coded strings.

## Screen inventory → what to build

| # | PNG / HTML | Screen / state | Build step |
|---|---|---|---|
| 01 | Splash | Native splash (flutter_native_splash, already configured) | 1 |
| 02 | Main | Home | 4 |
| 03 | Step1Options | Step 1 – ready state | 4 |
| 04 | Step2Criteria | Step 2 – weights = 100% | 4 |
| 05 | Step3Rate | Step 3 – all rated for current criterion | 4 |
| 06 | Results | Results (with Adjust & Re-rank + "Saved to your History") | 4 (Adjust button wired in 6, Saved note in 5) |
| 07 | Details | Decision Details (scrolling) | 4 |
| 08 | History | History list | 5 |
| 09 | HistoryEmpty | History empty state | 5 |
| 10 | Summary | Saved decision summary | 5 |
| 11 | DialogDelete | Delete confirmation dialog | 5 |
| 12 | Step1Errors | Step 1 – blank title, blank option, duplicate option | 4 |
| 13 | Step2Errors | Step 2 – over 100%, duplicate + blank criterion | 4 |
| 14 | DialogLeave | Leave decision dialog | 4 (system Back in 6) |
| 15 | ResultsTie | Results – tie | 4 |
| 16 | Step1Empty | Step 1 – starting state (2 empty options, remove disabled) | 4 |
| 17 | Step1Max | Step 1 – 6 options, Add disabled | 4 |
| 18 | Step2Under | Step 2 – under 100% | 4 |
| 19 | Step2Min | Step 2 – single criterion at 100% | 4 |
| 20 | Step3Unrated | Step 3 – nothing rated | 4 |
| 21 | Step3Incomplete | Step 3 – one option still to rate (pink highlight) | 4 |
| 22 | Step2Adjust | Adjust & Re-rank – Step 2 with banner | 6 |
| 23 | Step3Adjust | Adjust & Re-rank – rate only the new criterion | 6 |
| 24 | ResultsUpdated | Adjust & Re-rank – updated results | 6 |

## Shared layout (every inner screen)

- Dark purple `#3D365C` header: back arrow (left), "EenieMeenie" wordmark (centre),
  home icon (right). History has no back/home (top-level, uses bottom nav).
- Light body `#FDF8FD` with 44 dp rounded top corners, scrolling, 24 dp side padding.
- Cloud band (`assets/illustrations/clouds_bottom_band.svg`) fixed at the bottom of
  inner screens. Home uses `clouds_home_top.svg` + `clouds_home_bottom.svg`.
- Steps 1–3 show the step indicator: "Step N of 3 · Your options / Your criteria /
  Rate your options".
- Screen titles in Chango; everything else ABeeZee. Widgets for all of this already
  exist in `lib/widgets/` – use them.

## Exact copy (static text)

**Home (02):** tagline "Your decision-making companion." · hero "Too many choices?" ·
sub-hero "Let's figure it out." · body "Compare what matters. Find what fits." ·
button "Start a new decision →" · bottom nav "Home", "History". Star mascot sits on
the top cloud edge at the right. (NOT "Can't decide?")

**Step 1:** title "What do you need help deciding on?" · field hint "e.g. Which laptop
to buy?" · heading "Your options (2–6)" + counter "3 / 6" · option hints "Option 1",
"Option 2"… · "Add another option" · button "Next →".

**Step 2:** title "What matters most?" · subtitle "Add your criteria and set importance
weights." · heading "Your criteria (1–6)" + counter · "Add criterion" (at 6 criteria
it turns dashed/grey, like Step 1, with "You’ve reached the maximum of 6 criteria."
under it) · total box (messages from `Step2Validation.totalMessage`) · "Next →".

**Step 3:** title "How does each option do?" · criterion card "Criterion N of M",
name, "40% importance", progress bars, "2 of 3 options rated" · tip box
"1 = poor fit · 5 = great fit for you." + second line, the same for every criterion:
"Higher means a better fit for you. For costs like price, cheaper earns a higher
rating." (the mockups show "For Price, …"; that was sample text, do not use the
criterion name) · button "Next: <next criterion> →", on
the last criterion "See results →".

**Results:** title "Here's your ranking!" (tie screen same) · note "Saved to your
History" (step 5) · cards with rank badge, name, "78%", bar, "Strongest on …" ·
"What stood out" box + disclaimer · buttons "Adjust & Re-rank" (yellow, refresh icon)
and "View Decision Details" (outlined, chart icon).

**Details:** title "Decision details" + decision title as subtitle · "Your priorities"
card (stacked weight bar + legend with %) · "How the score works" lavender card with
"points = rating ÷ 5 × weight" · "Score breakdown" – one card per option (rank badge,
name, "78 / 100", stacked points bar, table: Criterion | Your rating (dots) | Points) ·
"What stood out" bullet list (`Insights.detailsHighlights`) + note "These scores reflect
the weights and ratings you entered. Change them anytime to see a different view." ·
button "Back to results".

**Dialogs:** Leave – "Leave this decision?" / "You haven't finished yet. If you leave
now, your options, criteria and ratings won't be saved." / "Keep editing" (filled) /
"Leave without saving" (pink outline). Delete – "Delete this decision?" /
"“<title>” will be removed from your History. This can't be undone." / "Keep it" /
"Delete".

**History (step 5):** title "Your decisions", subtitle "Look back at what you
compared.", sections "THIS WEEK" / "EARLIER", cards: title, "Nov 24 · 3 options",
chip "Top match: Ultrabook · 78%", chevron. Empty: sleeping star on a cloud,
"No decisions yet", "When you finish a decision, it'll be saved here so you can look
back anytime.", "Start a new decision →".

**Summary (step 5):** decision title, "Decided on Nov 24, 2026", pink "Top match" card,
"Full ranking" list, "Your priorities" chips, "View Decision Details", "Delete this
decision" (text button, pink trash icon).

**History and Summary rules (decided with the user):**
- Tie on a History card chip: two tied → "Tie: Budget pick & Ultrabook · 76%" (tied
  names in the order they were entered); three or more → "Tie: 3 options · 76%". The chip
  may wrap to 2 lines, then ends with an ellipsis.
- Tie on Summary: the pink card label reads "Top match (tie)" and shows the tied names.
- Summary is view-only for good: only "View Decision Details" and "Delete this decision".
  Editing an old decision from History is out of scope. Adjust & Re-rank lives on Results.
- History is newest first by `updatedAt`. "THIS WEEK" = the last 7 days, "EARLIER" =
  older. "Decided on …" uses `updatedAt`. Cards show the date of `updatedAt`.
- Details opened from Summary ends with "Back to summary" (returns to Summary). Opened
  from Results it ends with "Back to results".
- After Delete: back to History and a snackbar "Decision deleted".
- Saving is by decision id: going back from Results, changing something and returning
  updates the same History entry, never adds a second one.
- Saved data that cannot be read is skipped silently (logged only); the rest still show.
  If nothing is readable, show the empty state.

**Adjust & Re-rank (step 6):** yellow banner "Adjusting “<title>”" / "Your options,
weights and ratings are kept. Leaving now keeps your original result."; Step 3 banner
"1 new criterion to rate" / "Your earlier ratings for … are kept."; new criterion gets
a yellow "New" tag; results note "Updated in your History (no duplicate)".

## Behaviour rules

- Options 2–6, criteria 1–6, weights 5% steps from 5%, total exactly 100%, ratings 1–5
  with none pre-selected. Limits live in `lib/core/app_limits.dart`.
- Remove (⊗) disabled at the minimum; Add becomes dashed/grey at the maximum.
- Errors show after a field loses focus; Next stays disabled with a helper line
  explaining why (`helperMessage` in `lib/logic/validation.dart`).
- Step 3 visits criteria in order; in Adjust mode only criteria needing ratings.
- Results are auto-saved to History (step 5); Adjust & Re-rank updates the same entry.
- Back / Home / Android system Back on Steps 1–3 → Leave dialog, skipped if nothing has
  been entered.
- Wording never tells the user what to choose. Keep the disclaimer.

## Step 6 implementation notes (cases the mockups do not show; please confirm)

- **Adjust & Re-rank works on a copy.** The saved result and History entry stay as they
  were until the user finishes (See results). Leaving (Back, Home, Android Back) drops the
  copy. There is no Leave dialog in Adjust, because the yellow banner already says
  "Leaving now keeps your original result". Back returns to the original Results, Home goes
  to the Home tab.
- **Nothing new to rate** (only weights changed or a criterion was removed): Step 2's
  "Next" goes straight to the updated Results; Step 3 is skipped.
- **Several new criteria:** the Step 3 banner reads "2 new criteria to rate" (singular in
  the mockup: "1 new criterion to rate"), and lists the kept criteria with
  `Insights.joinNames`. Every criterion that needs a rating gets the "New" tag.
- **"What stood out" after Adjust** (`Insights.adjustedSummary`): written from the numbers
  for the case in mockup 24 (a criterion was added): which option gained most from it,
  then, if one applies, "With <criterion> at N%, <option>'s lead on <criterion> counts for
  less." For any other change the normal Results summary is used.
- **Results after Adjust:** title "Here's your updated ranking!" and the note "Updated in
  your History (no duplicate)".
- **Back / Home / Android Back on Steps 1–3** all show the Leave dialog (skipped when
  nothing has been entered), as written in "Behaviour rules". The header arrow therefore
  does not go back one step. Android Back on the History tab returns to the Home tab.
- **Contrast:** secondary text is `#5D5478` (was `#6E6589`, only 3.8–3.9:1 on the lavender
  and pink cards). The over-100% total "110%" keeps the brand pink as designed; it is 2.8:1
  on the pale error box (3:1 needed for large text) and is left for the user to decide.

## Splash animation (approved 2026-12-05)

Approved from the canvas preview "EenieMeenie animated splash preview" (claude.ai).
Layout, text and colours stay as `mockups/Splash.html`; only the star and the motion change.

- **Star:** the dizzy star (spiral eyes, worried brows, wavy mouth, pink cheeks, dark
  `#3D365C` outline, cream `#FDE8CC` border, soft `#FCD9A1` glow), redrawn as vectors from
  the user's picture: `assets/illustrations/star_dizzy_body.svg`, `star_dizzy_glow.svg`,
  `star_dizzy_eye.svg`. A 140 dp frame (glow included), centred where the mockup's 120 dp
  star is, so the wordmark and tagline keep their places. Home keeps the smiling star.
- **Timeline** (`lib/screens/splash_timeline.dart`), from the first frame:
  - 0 ms: star already in place, as in the native splash (no jump).
  - 0–470 ms: pop 100% → 112% (156 ms) → 95% (312 ms) → 100% (468 ms).
  - 470–2000 ms: sway −8° → +7° → −6° → +4° → 0°, with a 4 dp float up and back.
  - Throughout: spiral eyes turn once per 900 ms; glow breathes 55% → 100% → 55% every 1.3 s.
  - 156–468 ms: wordmark fades in, rising 12 dp; 260–572 ms: tagline, same.
  - Sparkles twinkle (70–100% size, 55–100% opacity, 1.6 s, staggered); dots hop 6 dp in a
    wave (600 ms, 120 ms apart).
  - 2000 ms: continues to Home with the existing 300 ms fade. The star cross-fades from dizzy
    to smiling while it flies to Home (the Hero flight).
- **Reduced motion:** the still mockup (everything in place, nothing moves).
- **Native splash:** `assets/splash/*.png` show the same star at rest (glow 55%).
- Not carried over from the preview: the 0.6 dp mouth wiggle (too small to see).
