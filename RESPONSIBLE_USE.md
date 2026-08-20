# Responsible Use

This tool is for personal troubleshooting of a visible macOS UI behavior. It should be used cautiously because it relies on a preference area Apple may change.

Recommended flow:

1. Run `status`.
2. Read the disable/enable plan.
3. Run `apply-* --dry-run`.
4. Keep or create a backup before any change.
5. Only run a guarded apply command if you understand it may change system UI behavior.
6. Reboot or log out/in only if you choose to and only after saving your work.

Do not use this on managed/work Macs without administrator approval. Do not bundle this as a one-click remover. Public copy should frame it as a doctor/toggle assistant, not as an aggressive system modifier.
