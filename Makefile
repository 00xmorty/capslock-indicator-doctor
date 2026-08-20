.PHONY: help test demo verify-release

help:
	@printf '%s\n' 'make test            - run the non-mutating smoke suite' 'make demo            - print read-only status and guarded dry-run output' 'make verify-release  - verify the public payload boundary, privacy, and tests'

test:
	@if [ -f tests/test_capslock_indicator_doctor.sh ]; then \
		bash tests/test_capslock_indicator_doctor.sh; \
	else \
		bash ../../tests/test_capslock_indicator_doctor.sh; \
	fi

demo:
	@zsh ./capslock-indicator-doctor.zsh status
	@printf '\n'
	@zsh ./capslock-indicator-doctor.zsh apply-disable --dry-run

verify-release: test
	@set -eu; \
	files='.github/workflows/smoke.yml Makefile capslock-indicator-doctor.zsh README.md RELEASE_NOTES.md SAFETY_POLICY.md RESPONSIBLE_USE.md SECURITY.md SAMPLE_OUTPUT.md DEMO_TRANSCRIPT.md LICENSE SHA256SUMS'; \
	privacy_files='.github/workflows/smoke.yml capslock-indicator-doctor.zsh README.md RELEASE_NOTES.md SAFETY_POLICY.md RESPONSIBLE_USE.md SECURITY.md SAMPLE_OUTPUT.md DEMO_TRANSCRIPT.md LICENSE'; \
	for file in $$files; do \
		test -f "$$file" && test ! -L "$$file" || { printf 'FAIL: invalid release file: %s\n' "$$file" >&2; exit 1; }; \
	done; \
	if [ -f tests/test_capslock_indicator_doctor.sh ]; then smoke=tests/test_capslock_indicator_doctor.sh; else smoke=../../tests/test_capslock_indicator_doctor.sh; fi; \
	test -f "$$smoke" && test ! -L "$$smoke" || { printf 'FAIL: invalid smoke test: %s\n' "$$smoke" >&2; exit 1; }; \
	if grep -En '/Users/[^/[:space:]]+|-----BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY-----|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}' $$privacy_files; then \
		printf '%s\n' 'FAIL: release files contain a private path or credential-like token' >&2; exit 1; \
	fi; \
	shasum -a 256 -c SHA256SUMS; \
	printf '%s\n' 'ok capslock-indicator-doctor checksums'; \
	printf '%s\n' 'ok capslock-indicator-doctor privacy scan'; \
	printf '%s\n' 'ok capslock-indicator-doctor release boundary'
