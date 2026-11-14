---
disable-model-invocation: true
name: buildup
description: Orchestrate UI improvements for a user-defined surface or scope through baseline screenshots, independent whole-scope judging, focused implementation rounds, score tables, and annotated before/after evidence. Use for iterative UI quality campaigns, rather than isolated styling fixes.
---

# BuildUp

BuildUp improves an existing UI through repeated, evidence-based rounds. The user defines the surface or scope; the lead agent owns the entire cycle: baseline, independent review, prioritization, implementation, verification, fresh screenshots, regrading, and a clear round report. Never make the user coordinate the builders or reconcile their findings.

## Establish the brief

Start from the user's requested scope: a component, flow, page, group of pages, or whole application. Ask for scope only if missing. Infer routine implementation details from the product and existing design system.

Record a compact working brief in temporary session artifacts:

- Included surfaces and explicit exclusions; user tasks the UI must support.
- Binding user decisions and approved design details. Keep these updated as feedback arrives.
- Screenshot matrix: routes, entry points, desktop and phone widths, supported themes, and important states.
- Review panel, available execution capacity, target score, and round budget.
- Baseline commit and current round commit, plus the artifact location.

Use the user's chosen reviewers and settings when supplied. Otherwise use two independent reviewers if delegation is available and permitted. Do not name or require a particular provider or model in this workflow. Disclose unavailable reviewers and do not silently substitute. If independent review cannot run, label any self-review honestly; it cannot establish panel consensus.

Default target: every reviewer gives the scoped UI at least 9/10 Overall, with no unresolved material regressions. A user-specified target takes precedence. Do not lower the target or redefine success to manufacture completion.

Pause after round 1 for user direction unless they have already authorized continuous rounds. In continuous mode report every round and continue until the target, a requested pause, or the plateau/budget stop below.

## Baseline before redesign

Read the product intent, repository instructions, and relevant design guidance. Preserve the product's identity and working behavior. Identify the actual design problem before selecting a new aesthetic.

Capture and grade the existing UI before changing it. For an app-wide request, inventory all routes, including Settings, secondary pages, dialogs, empty screens, and less prominent features. Do not let the first few attractive screenshots stand in for the entire scope.

Use a dedicated checkout and isolated local/test data when the environment supports them; follow the repository's own checkout conventions. Keep the main checkout and developer's servers untouched. Use approved browser/capture tools and record only processes you own for later cleanup. Do not test against live money or production writes.

Hold the comparison conditions fixed: route, viewport, theme, data, scroll position, and loaded state. Separate genuine loading/error defects from unavailable local services. Mark missing evidence as unverified. Keep baseline captures immutable, and capture every round separately.

If scope expands, capture a baseline for the added surfaces and start a new coverage series. Do not present a change in sample coverage as a design improvement or regression.

Optional competitors: choose relevant products with the user or infer suitable references. Grade them using comparable evidence and the same rubric. If only remembered impressions are available, label them unverified context and exclude them from quantitative comparisons and acceptance gates. Never invent competitor scores.

## Shared grading rubric

Every reviewer evaluates every applicable criterion across the entire scoped screenshot set. Execution may be split by area; evaluation must never be split that way.

| Criterion | What to inspect |
| --- | --- |
| Typography | Readability, type scale and weights, number formatting, line length, wrapping, and clear distinctions between page titles, section labels, and content. |
| Hierarchy | What draws the eye first; the order of primary information and actions; duplicated headings or controls; important content visible without needless scrolling. |
| Spacing & density | Shared alignment and page edges, rhythm, padding, card height, wasted space, truncation, overflow, and useful information density on desktop and phone. |
| Color & contrast | Legible text and controls in each theme; restrained accents; meaningful status colors; visible selection and disabled states; no reliance on color alone. |
| Iconography | Consistent icon family, scale and weight; recognizable meaning; distinct symbols for distinct actions; accessible names and visible dropdown affordances. |
| Consistency & polish | Coherent cards, corners, controls, titles, navigation, empty/loading/error states, and interaction feedback across entry points. No local fix that breaks another surface. |
| Clarity | Understandable copy and numbers, obvious next actions, sensible grouping, disclosure and selection behavior, usable keyboard/touch interaction, and ways to undo or exit. |
| Overall | A holistic judgment of task usefulness and visual quality supported by the preceding criteria. Report independently; do not disguise an arbitrary average as this judgment. |

Scores are out of 10. Calibration: 5 = usable with conspicuous problems; 7 = coherent but visibly rough; 8 = strong with clear remaining defects; 9 = excellent across the covered matrix with only minor refinements; 10 = exceptional, reserved for unusually complete evidence. Decimal scores express judgment, not measurement precision.

A screenshot cannot establish interaction quality. Include relevant interaction checks or recordings; state what remains untested. A high average cannot erase broken tasks or a substantially weaker surface.

## Each improvement round

1. **Independent review.** Give every reviewer the same complete evidence, rubric, product context, scope, user decisions, and immutable baseline. Ask for category scores, Overall, surface-specific findings, regressions, top actionable fixes, and a verdict: CONTINUE with estimated potential gain, or MAXED with reasons. Keep initial judgments independent; do not ask reviewers to agree or reveal other reviewers' scores before they grade. Use fresh review runs for rechecks under the host's delegation rules.
2. **Synthesize.** Combine duplicate findings into one prioritized queue. Fix broken tasks, regressions, overflow, and major hierarchy problems before minor styling. Every item names the surface/state, visible defect, intended result, acceptance check, and owner. Reviewer requests are proposals: user decisions and product semantics govern. Do not change meaningful domain behavior just to improve a screenshot.
3. **Implement.** Give builders small briefs with non-overlapping file ownership. A shared-components builder and page-layout builder often work well; a narrow scope may need only one builder. Both still follow the same brief and user decision ledger. The lead resolves gaps, conflicts, and small follow-ups directly. Integration is the lead's responsibility.
4. **Verify and capture.** Integrate the whole round, run the smallest meaningful behavior tests plus required type/import checks, and inspect the affected entry points, viewport/theme matrix, reverse actions, and loading/empty/error states. Re-capture the complete scoped matrix from the integrated revision. Fix any obvious regressions before regrading. Reviewers must see what is actually on the branch, not screenshots from before the latest edits.
5. **Regrade and report.** Each reviewer grades the full fresh set against the original baseline and the preceding round, using the unchanged rubric. Preserve their independent scores and dissent. Show the score table, annotated visual changes, regressions, remaining work, checks, and the next round's focus. Respect the user's chosen pause/continue mode.

## Round report format

Lead with round number, result, and whether the target is met. Show the same table each round; append new rounds without overwriting past scores. Each judge has a stable neutral label. Keep baseline scores fixed; if a reviewer corrects a score, record the correction explicitly.

Use this structure, extending the judge columns for the actual panel. Dashes below are placeholders for real grades, never default scores.

| Criterion | Baseline J1 | Baseline J2 | Baseline mean | R1 J1 | R1 J2 | R1 mean | R2 J1 | R2 J2 | R2 mean |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Typography | — | — | — | — | — | — | — | — | — |
| Hierarchy | — | — | — | — | — | — | — | — | — |
| Spacing & density | — | — | — | — | — | — | — | — | — |
| Color & contrast | — | — | — | — | — | — | — | — | — |
| Iconography | — | — | — | — | — | — | — | — | — |
| Consistency & polish | — | — | — | — | — | — | — | — | — |
| Clarity | — | — | — | — | — | — | — | — | — |
| **Overall** | — | — | — | — | — | — | — | — | — |

Do not average missing reviewers as zero or imply that a single reviewer is panel agreement. Label partial panels and changes to panel membership; avoid treating their aggregate change as a clean improvement. For many rounds, keep a compact Overall history alongside the full current-round category table and an accessible full history artifact. Add competitor columns only when comparable evidence exists.

Accompany the grades with:

- **What should visibly change:** numbered annotations on matched before/after screenshots, with a short explanation of where to look and the effect on the user. Show the original baseline versus current and, where useful, the previous round versus current. Include both themes when applicable and phone evidence for responsive changes. Supply a short recording for changed motion or timing. Use the host's required rendering/embedding mechanism; a file path alone is not a visual presentation.
- **Remaining defects and regressions:** concrete, surface-specific findings, including reviewer disagreement. A compact surface table can expose a weak page hidden by the overall score.
- **Validation and next step:** actual checks passed, any unverified behavior, whether the panel target is met, and the next round's bounded priorities or the reason to stop.

## Steering, cost, and stopping

User feedback changes the working brief immediately. Record approved choices and rejected treatments so builders do not reintroduce them in later rounds. Tell reviewers to judge execution within those choices; preference alone is not a defect, but a broken interaction or accessibility problem still is.

Keep delegation proportional to the scope and available usage. Use concise briefs, shared evidence, and short finding lists. Do not launch duplicate builders or extra judges without a purpose. If a participant hits a limit, inspect and verify completed work, disclose the gap, and follow the user's replacement/degraded-panel instructions. Do not claim missing review has happened.

Default plateau guard: if the panel mean Overall improves by less than 0.2 for two consecutive comparable rounds, or all reviewers report MAXED while still below target, stop initiating rounds. Present the remaining gaps and ask whether to continue, change scope, or stop. Also stop at a user-defined round/cost limit. This is an honest pause, not target achievement. Finish integration and verification of work already in progress before handback.

Successful completion requires every participating reviewer to meet the agreed target on the latest integrated evidence, all material regressions resolved, and required verification passing. Extra edits after the last grade invalidate claims that the final revision earned that grade; recheck affected evidence before claiming the target.

The lead handles delivery through the existing review workflow. Create a PR only when authorized; keep the request together, describe the final visible behavior, and use required PR linking/check-watching tools. Merge or promote a release only when the user asks. A merged PR or local build is not proof of production verification.

Close with the actual result, open limitations, artifact/revision location, and worktree/branch if relevant. Remove owned temporary servers and merged worktrees when authorized. Never delete uncommitted or unique work merely to make the workspace look tidy.
