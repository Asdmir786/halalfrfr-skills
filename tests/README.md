# Routing Evaluation Cases

This directory contains representative trigger/routing cases for the unified HalalFrFr skill system.

The suite covers:

- frontend design and engineering
- frontend architecture and redesign
- resource intelligence
- responsive, motion, 3D, accessibility, and QA
- PRD/product specification
- full-stack architecture
- frontend-backend contracts
- backend and data architecture
- auth and authorization
- validation/error consistency
- framework integration
- full-stack QA

Each case declares the expected primary skill.

## Run a routing evaluation

Run these commands from the repository root with Python 3.9 or newer.

```sh
python tests/evaluate-routing.py --codex --case FS010 --case REV-01 --save-answers routing-answers.json
python tests/evaluate-routing.py --answers routing-answers.json --case FS010 --case REV-01
```

`--codex` uses the current published Codex CLI and its saved login. It sends one fixture prompt and the generated HalalFrFr skill catalog per case to Codex for classification. The expected answer is held back for scoring. This measures how Codex selects from the package catalog in a controlled prompt.

`--answers` scores recorded selections offline. Supply a JSON object such as `{"FS010": "fullstack-qa", "REV-01": "find-bugs"}`. To evaluate a host application's routing, record which primary skill it actually selected for each fixture before consulting the expected answers. Record the host, model, package revision, and invocation separately when keeping those results as evidence.

Repeat `--case` for a focused run, or use `--all` to select every case. `--save-answers` writes the Codex results to a new file for offline scoring. The runner exits with 0 when all selected cases match, 1 when a scored selection differs, and 2 when an input error or missing result prevents complete scoring. The repository's regular checks validate the fixtures and catalog without calling a model.
