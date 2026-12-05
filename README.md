# PetClinic runtime-model discovery artifact

Spring PetClinic can return a successful HTTP response with the correct owner while omitting a known visit. This experiment uses service metrics and distributed traces to predict how often each requirement is met, then checks the predictions against the responses.

## Run the demo

Start Docker Desktop or Docker Engine with Compose and Linux/amd64 containers.
Set `PETCLINIC_SOURCE_URL` to the study's Anonymous GitHub repository link
or a direct HTTPS ZIP link. Use the snapshot that contains
`experiment/scripts/review_replay.py`. The review copy can set the URL in
`.env`. Use `.env.example` as the template.

On Windows, double-click **Reproduce.cmd**. If the source URL is missing,
the launcher asks for it. On macOS or Linux, run

```sh
docker compose run --rm demo
```

The container downloads the source snapshot into its temporary directory and
runs its replay script with the measurements for pair 1 included here. Each
run saves its results under `output/`.

The terminal ends with **REPLAY OK**. Open `report.md` in the new `output/demo-*` directory to see the predictions and observed counts. The first recorded pair gives the following results.

| Requirement | Control | Circuit breaker open on one gateway |
| --- | ---: | ---: |
| Correct owner and known visit | 6,000 / 6,000 | 5,940 / 6,000 |
| Correct owner | 6,000 / 6,000 | 6,000 / 6,000 |

For the visit requirement under treatment, EmaC and the hand-maintained dynamic model both predict 99.0%. The frozen model predicts 100%. The target is 99.5%. All three estimates are computed before the held-out responses are read.

## Reproduce the complete study

| Command | Result |
| --- | --- |
| `docker compose run --rm reproduce` | Rebuild the trace graphs from the original Jaeger chunks, rerun discovery and secondary analyses, and score 240,000 recorded responses across 20 control/treatment pairs. |

For `reproduce`, extract the complete recorded evidence into `evidence/` so
that `evidence/pair-01/` through `evidence/pair-20/` are present. The original
study's `experiment/README.md` describes how to collect fresh measurements.

`journeys.json` contains per-journey values. `aggregate/report.md` summarizes
the study.

## Inspect or reuse the materials

The downloaded source contains the analysis code and reference results.
`experiment/README.md` describes the protocol, and
`experiment/journey-contract.json` defines the requirements.
Each condition under `evidence/pair-NN/` contains the bootstrap and measurement
metrics, raw Jaeger chunks and normalized traces. That condition's
`outcome/oracle-summary.ndjson.gz` contains the independent response labels.

The authors' code, documentation and study data are distributed under the
MIT License in `LICENSE`. The study source identifies the pinned upstream
PetClinic revision and its license.
