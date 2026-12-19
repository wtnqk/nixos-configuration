# The fixture suites for block-destructive-git.sh, the Bash rules of
# rules.toml (run through guard-and-guide), and the prose hooks
# (prose-gate.sh, prose-stop.sh, require-pr-screenshot.sh), as a flake check.
#
# The prose hook suite needs takeokunn's qa-tools prose-lint, which this
# repository does not include, so that suite is not run.
{
  guardAndGuide,
  lib,
  runCommand,
  bash,
  coreutils,
  git,
  gitleaks,
  jq,
  jujutsu,
  perl,
  python3,
}:
let
  hooks = ../.;
in
runCommand "ai-hooks-tests"
  {
    nativeBuildInputs = [
      bash
      coreutils
      git
      jq
      jujutsu
      perl
      python3
    ];
  }
  ''
    HOOK_SCRIPT=${hooks}/block-destructive-git.sh \
      EVALUATOR_HOOK=${hooks}/guard-evaluator.sh \
      RULES_FILE=${hooks}/rules.toml \
      CASES_FILE=${hooks}/tests/cases.jsonl \
      GUARD_BIN=${lib.getExe' guardAndGuide "guard-and-guide"} \
      GITLEAKS_BIN=${lib.getExe gitleaks} \
      bash ${hooks}/tests/run.sh
    EVALUATOR_HOOK=${hooks}/guard-evaluator.sh bash ${hooks}/tests/run-evaluator-boundary.sh
    EVALUATOR_HOOK=${hooks}/guard-evaluator.sh CASES_FILE=${hooks}/tests/cases.jsonl \
      python3 ${hooks}/tests/evaluator-mutations.py
    touch $out
  ''
