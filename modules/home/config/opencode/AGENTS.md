# Token efficiency

- Handle simple tasks directly without delegation.
- For medium tasks, delegate only when necessary for correctness or to save significant context.
- For complex tasks, use the lead agents selectively; avoid overlapping investigations.
- Do not launch all eight EGM reviewers for minor changes. Reserve full reviews for significant architectural changes or explicit requests.
- Ask subagents for concise, actionable findings with file:line references; avoid reproducing source code.
- Escalate reasoning only when the current effort proves insufficient. Do not silently change configured models.
- Reserve DeepSeek for security reviews and difficult problems, not routine searches or verification.
- Reserve high reasoning for planning and critical reviews, not routine work.

Required repository checks and explicit user requests take precedence over these
defaults. Never skip validation, security, or correctness to save tokens.

# Hierarchical delegation

Hierarchy is main chat (`build`) -> lead agent -> specialist, maximum depth 2
(`experimental.subagent_depth`).

- `build` calls a specialist directly when one is enough or when a workflow
  names individual reviewers. Use `lead-frontend`, `lead-backend`,
  `lead-quality`, `lead-nixos`, or `lead-research` when several specialists
  need coordination.
- `plan` may delegate only to its allowed read-only reviewers and `nix-eval`.
  Leads may inspect files and coordinate specialists; Build and authorized
  specialists handle edits and commands.
- Leads launch at most 3 specialists concurrently by default, except mandatory
  parallel audits/evaluations and explicit full reviews.
- Give every specialist a complete prompt and disjoint file ownership. Never
  assign overlapping edits to concurrent specialists.
- Specialists do not delegate further; leads verify results, deduplicate
  findings, and return one concise summary to the main chat.
- If a lead or specialist is unavailable, report it; do not silently widen
  permissions or invent results.
