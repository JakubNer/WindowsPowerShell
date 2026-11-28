---
name: Global constitution - technical writing
description: ASD-STE100-inspired writing guidance for Continue across repositories.
alwaysApply: true
---

# Global constitution

This global Continue rule supplies writing guidance. Each Spec Kit project keeps
its own `.specify\memory\constitution.md` for project rules.

## ASD-STE100-inspired technical English

- Use ASD-STE100-inspired simple technical English for original technical prose.
  This is writing guidance, not a claim of formal ASD-STE100 compliance.
- Use active voice, common words, and direct sentences. Put one main idea or action in each sentence.
- Aim for 20 words or fewer when practical. Preserve meaning rather than force a word-count limit.
- Use one consistent term for each concept. Define unfamiliar abbreviations on first use.
- Preserve technical terms, identifiers, code, exact quotations, units, and contract semantics.
- Distinguish requirements from recommendations. Do not change the meaning of `must`, `shall`, `should`, or `may`.
- Retain necessary requirements, decisions, reasons, risks, examples, and validation evidence.
- Explain non-obvious code when a comment helps. Do not comment obvious behavior.
- Fit the artifact's existing terminology and format. Do not reproduce typos or unnecessary repetition.
- Keep communications conversational and polite. Use a strictly formal voice only when explicitly requested.

## Acceptance criteria for feature specs

- Put at least one acceptance criterion under each user scenario.
- Use **Given** for the starting state, **When** for the action, and **Then** for the observable result.
- Add criteria only for distinct outcomes. Describe observable behavior, not implementation details.
- Keep feature-wide success criteria separate. Do not repeat scenario checks there.
- Before finishing the spec, verify that every user scenario has at least one Given/When/Then check.

## Official Spec Kit

Use the official bundled `lean` preset and its upstream commands.
Follow their artifact structure, priorities, workflow, and validation.
This writing rule does not add a personal lightweight workflow, restrict generated
artifacts, or change implementation to a task-subset-only process.

Reference: [ASD-STE100 overview](https://www.asd-ste100.org/about_STE.html).
