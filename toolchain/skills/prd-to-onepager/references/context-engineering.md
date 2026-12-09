# Context-engineering notes for PRD one-pagers

## Atomic findings

1. Context is assembled from more than the user prompt: persistent instructions, skills, memories, tools, and current references all influence action.
2. More context is not automatically better. Conflicting or repeated directions force needless reconciliation and can reduce task quality.
3. Strong current models can apply situational judgment. Preserve hard invariants and safety boundaries; remove universal rules that only encode a past workaround or a preferred style.
4. An expressive interface communicates permitted actions and state better than a collection of usage examples. In a one-pager, behavior rows, authority, states, and acceptance evidence are the interface.
5. Progressive disclosure keeps high-detail material out of the always-read brief. The one-pager identifies the decision-relevant route; authoritative specs, code, schemas, tests, and mockups remain linked references.
6. Rich artifacts can carry requirements with higher fidelity than prose. Prefer a schema, contract, test suite, UI artifact, or existing implementation path when one exists.
7. Diagnostics should find invalid configuration, missing/duplicated context, stale assumptions, broken dependencies, and context overload before execution.

## Applying the findings

| Context-engineering principle | One-pager mechanism |
|---|---|
| Judgment over generic control | State outcome, invariants, and risk; avoid prescribed internal steps unless required |
| Interface over examples | Write Given/trigger → must → observable result rows |
| Progressive disclosure | Keep detailed material as named references and load it when the row requires it |
| High-fidelity evidence | Link primary PRD, API/schema, mockups, test fixtures, dashboards, or code paths |
| Diagnostic cleanup | Run the one-pager doctor before execution |
| Preserve agency | Separate explicit requirements from derived conclusions and decisions still owned by people |

## Claude Code `doctor`: relevant diagnostic model

`/doctor` runs a setup checkup for installation and configuration, can propose/apply confirmed fixes, and is recommended for uncertainty about setup. Current official troubleshooting material explicitly says it checks installation, settings, extensions, and context usage; use `/mcp` separately to inspect MCP server status. From the shell, `claude doctor` is the fallback when the interactive product does not start.

The command's released diagnostics scope has grown across versions. Official release notes describe configuration/schema diagnostics, installation/update health, stale plugin/marketplace entries, plugin-component configuration problems, search tool path reporting, and update-attempt information. Exact checks are version- and environment-dependent; never claim that `doctor` has validated a category unless its output says so.

For this skill, do not imitate CLI implementation details. Transfer its method:

1. inspect the assembled execution context;
2. test a bounded checklist of concrete failure modes;
3. distinguish a confirmed defect from a warning or unknown;
4. present a safe repair or explicitly preserve the unresolved decision;
5. make remediation user-confirmed when it changes external state.

## Sources

- Anthropic, [The new rules of context engineering for Claude 5 generation models](https://claude.com/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models), July 24, 2026.
- Anthropic, [Claude Code troubleshooting](https://code.claude.com/docs/en/troubleshooting) (doctor scope and fallback guidance).
- Anthropic, [Claude Code commands](https://code.claude.com/docs/en/commands) (setup-checkup behavior).
- Anthropic, [Claude Code changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md) (version-dependent diagnostic coverage).
