/**
 * `$skill` mentions anywhere in the prompt.
 *
 * Typing `$` at the start of a word opens a fuzzy list of loaded skills; keep
 * typing to narrow it, Tab (or Enter) inserts `$name `. Tab on a half-typed
 * `$gri` with one match completes it straight away.
 *
 * On submit, the first mentioned skill is loaded the same way `/skill:name`
 * loads it (so it renders as a collapsed skill block), and any further skills
 * are listed with their paths for the model to read. Unknown names such as
 * `$HOME` are left alone, and messages starting with `/` pass through untouched.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { type AutocompleteItem, type AutocompleteProvider, fuzzyFilter } from "@earendil-works/pi-tui";

type Skill = { name: string; description?: string; path: string };

/** The `$query` being typed just before the cursor, or undefined outside one. */
export function mentionBeforeCursor(textBeforeCursor: string): string | undefined {
  return textBeforeCursor.match(/(?:^|\s)\$([a-z0-9-]*)$/)?.[1];
}

/** Skill names mentioned as `$name`, known skills only, first mention order, no repeats. */
export function mentionedSkills(text: string, skills: Skill[]): Skill[] {
  const byName = new Map(skills.map((skill) => [skill.name, skill]));
  const found = new Map<string, Skill>();
  for (const match of text.matchAll(/(?<=^|\s)\$([a-z0-9-]+)(?=$|[\s.,;:!?)])/g)) {
    const skill = byName.get(match[1]);
    if (skill) found.set(skill.name, skill);
  }
  return [...found.values()];
}

/** The prompt rewritten so pi loads the mentioned skills, or undefined when there is nothing to do. */
export function expandMentions(text: string, skills: Skill[]): string | undefined {
  if (text.startsWith("/")) return undefined;
  const [first, ...rest] = mentionedSkills(text, skills);
  if (!first) return undefined;
  const extra = rest.length
    ? `\n\nAlso read and follow these skills: ${rest.map((s) => `${s.name} (${s.path})`).join(", ")}`
    : "";
  return `/skill:${first.name} ${text}${extra}`;
}

function suggestions(skills: Skill[], query: string): AutocompleteItem[] {
  const matches = query ? fuzzyFilter(skills, query, (s) => s.name) : skills;
  return matches.map((s) => ({ value: `$${s.name}`, label: s.name, description: s.description }));
}

export default function (pi: ExtensionAPI) {
  const skills = (): Skill[] =>
    pi
      .getCommands()
      .filter((command) => command.source === "skill")
      .map((command) => ({
        name: command.name.replace(/^skill:/, ""),
        description: command.description,
        path: command.sourceInfo.path,
      }))
      .sort((a, b) => a.name.localeCompare(b.name));

  pi.on("session_start", (_event, ctx) => {
    if (!ctx.hasUI) return;
    ctx.ui.addAutocompleteProvider((current): AutocompleteProvider => ({
      triggerCharacters: ["$"],
      async getSuggestions(lines, line, col, options) {
        const query = mentionBeforeCursor((lines[line] ?? "").slice(0, col));
        if (query === undefined) return current.getSuggestions(lines, line, col, options);
        const items = suggestions(skills(), query);
        return items.length ? { items, prefix: `$${query}` } : null;
      },
      applyCompletion(lines, line, col, item, prefix) {
        if (!prefix.startsWith("$")) return current.applyCompletion(lines, line, col, item, prefix);
        const text = lines[line] ?? "";
        const before = text.slice(0, col - prefix.length) + item.value;
        const after = text.slice(col);
        const spaced = after.startsWith(" ") ? before : `${before} `;
        const next = [...lines];
        next[line] = spaced + after;
        return { lines: next, cursorLine: line, cursorCol: spaced.length + (after.startsWith(" ") ? 1 : 0) };
      },
      shouldTriggerFileCompletion(lines, line, col) {
        if (mentionBeforeCursor((lines[line] ?? "").slice(0, col)) !== undefined) return true;
        return current.shouldTriggerFileCompletion?.(lines, line, col) ?? true;
      },
    }));
  });

  pi.on("input", (event) => {
    if (event.source === "extension") return { action: "continue" };
    const text = expandMentions(event.text, skills());
    return text === undefined ? { action: "continue" } : { action: "transform", text };
  });
}
