"""Evaluate HalalFrFr routing fixtures against selected skill names."""

import argparse
import csv
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "skills/software-change-planning/references/generated-skill-registry.md"
CASES = ROOT / "tests/routing-cases.csv"


def load_catalog():
    catalog = {}
    for line in REGISTRY.read_text(encoding="utf-8").splitlines():
        if line.startswith("| `"):
            skill, _, _, _, _, description = line.split(" | ", 5)
            catalog[skill.removeprefix("| `").removesuffix("`")] = (
                description.removesuffix(" |").replace(r"\|", "|")
            )
    if not catalog:
        raise ValueError("The generated skill registry is empty.")
    return catalog


def run_codex(cases, catalog, model):
    executable = shutil.which("codex")
    if executable is None:
        raise ValueError("The Codex CLI is required for --codex.")
    command = [
        executable, "--ask-for-approval", "never", "exec",
        "--sandbox", "read-only", "--skip-git-repo-check", "--ephemeral",
        "--ignore-user-config", "--ignore-rules", "--no-read-memories",
        "--no-subagents", "--web-search", "disabled", "--disable", "shell_tool",
        "--disable", "apps", "--disable", "hooks", "--color", "never",
    ]
    if model:
        command.extend(["--model", model])

    selections, errors = {}, {}
    with tempfile.TemporaryDirectory(prefix="halalfrfr-routing-") as directory:
        schema_path = Path(directory) / "selection.schema.json"
        schema = {
            "type": "object",
            "properties": {"skill": {"type": "string", "enum": [*catalog, "none"]}},
            "required": ["skill"],
            "additionalProperties": False,
        }
        schema_path.write_text(json.dumps(schema), encoding="utf-8")
        command.extend(["--output-schema", str(schema_path), "-"])
        for case in cases:
            case_id = case["ID"]
            prompt = (
                "Choose the one primary skill from the supplied catalog that best fits "
                "the request, or 'none' if none fits. Classify the request only. "
                "Return your choice in the skill field.\n\n"
                + json.dumps({"catalog": catalog, "request": case["Prompt"]}, ensure_ascii=False)
            )
            try:
                process = subprocess.run(
                    command, cwd=directory, input=prompt, encoding="utf-8",
                    errors="replace", capture_output=True, timeout=120,
                )
                if process.returncode:
                    errors[case_id] = f"Codex exited with code {process.returncode}"
                    continue
                result = json.loads(process.stdout)
                choice = result.get("skill") if isinstance(result, dict) else None
                if not isinstance(choice, str) or (choice not in catalog and choice != "none"):
                    raise ValueError("the response did not contain a catalog selection")
                selections[case_id] = choice
            except subprocess.TimeoutExpired:
                errors[case_id] = "Codex timed out after 120 seconds"
            except (OSError, ValueError) as error:
                errors[case_id] = str(error)
    return selections, errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--codex", action="store_true", help="Ask Codex to classify the fixture prompts.")
    mode.add_argument("--answers", type=Path, help="Score a JSON object mapping case IDs to observed choices.")
    scope = parser.add_mutually_exclusive_group(required=True)
    scope.add_argument("--case", action="append", help="Case ID to evaluate. May be repeated.")
    scope.add_argument("--all", action="store_true", help="Evaluate every fixture.")
    parser.add_argument("--model", help="Codex model for this run.")
    parser.add_argument("--save-answers", type=Path, help="Write Codex choices to a new JSON file.")
    args = parser.parse_args()
    if not args.codex and (args.model or args.save_answers):
        parser.error("--model and --save-answers require --codex")

    try:
        catalog = load_catalog()
        with CASES.open(encoding="utf-8-sig", newline="") as stream:
            fixtures = list(csv.DictReader(stream))
        by_id = {case["ID"]: case for case in fixtures}
        if len(by_id) != len(fixtures) or not by_id:
            raise ValueError("Routing fixtures must be nonempty with unique case IDs.")
        requested = dict.fromkeys(args.case or by_id)
        unknown = requested.keys() - by_id.keys()
        if unknown:
            raise ValueError("Unknown case IDs: " + ", ".join(sorted(unknown)))
        selected = [by_id[case_id] for case_id in requested]
        for case in selected:
            if case["ExpectedPrimarySkill"] not in catalog:
                raise ValueError(f"Expected skill for {case['ID']} is missing from the registry.")

        if args.codex:
            if args.save_answers and args.save_answers.exists():
                raise ValueError(f"Answer file already exists: {args.save_answers}")
            print("Mode: Codex catalog classification", flush=True)
            choices, errors = run_codex(selected, catalog, args.model)
            if args.save_answers:
                with args.save_answers.open("x", encoding="utf-8") as stream:
                    json.dump(choices, stream, indent=2)
                    stream.write("\n")
        else:
            print("Mode: Recorded selections")
            choices = json.loads(args.answers.read_text(encoding="utf-8-sig"))
            if not isinstance(choices, dict) or any(
                not isinstance(choice, str) or not choice.strip()
                for choice in choices.values()
            ):
                raise ValueError("Answers must map case IDs to nonempty skill names.")
            errors = {}
    except (KeyError, OSError, ValueError) as error:
        print(f"Routing evaluation error: {error}", file=sys.stderr)
        return 2

    matched = mismatched = unscored = 0
    for case in selected:
        case_id, expected = case["ID"], case["ExpectedPrimarySkill"]
        if case_id not in choices:
            print(f"ERROR {case_id} {errors.get(case_id, 'no recorded selection')}")
            unscored += 1
        elif choices[case_id] == expected:
            print(f"PASS  {case_id} {expected}")
            matched += 1
        else:
            print(f"FAIL  {case_id} expected {expected}, selected {choices[case_id]!r}")
            mismatched += 1
    print(f"{matched} matched, {mismatched} differed, {unscored} unscored.")
    return 2 if unscored else int(mismatched > 0)


if __name__ == "__main__":
    sys.exit(main())
