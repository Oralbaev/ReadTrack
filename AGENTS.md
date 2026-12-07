# Development Rules

## Architecture
- Follow REQUIREMENTS.md.
- Use feature-first architecture.
- Use Provider, ChangeNotifier and http.
- Keep code simple, readable and maintainable.
- Avoid unnecessary abstractions and dependencies.

## Token Efficiency
- Do not spawn subagents unless explicitly requested.
- Read only relevant files.
- Avoid repeated repository scans.
- Avoid unnecessary refactoring.
- Do not repeat requirements in responses.
- Do not output complete source files in chat.
- Keep progress reports concise.

## Validation
- Run targeted tests for modified modules.
- Run full validation after major milestones.
- Run flutter pub get only when needed.
- Build release APKs for required milestones only.
- Fix root causes of errors.

## Documentation
- Create only mandatory course documentation.
- Skip defence-guide.md.
- Keep requirements-checklist.md concise.
- Do not generate unnecessary reports.

## Workflow
- Implement features sequentially.
- Create meaningful Git commits.
- Preserve working functionality.
- Report completed changes, validation results and blockers.
- Never sacrifice correctness or course requirements to save tokens.