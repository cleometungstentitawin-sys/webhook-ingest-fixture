# Studio recording: where to see **401** in GitHub Actions

Use this on **PR #3** while recording task **yn5e21d0**.

## Two failure phases

| Phase | Branch state | What fails in **integration** | Do you see **401**? |
|-------|----------------|--------------------------------|---------------------|
| **Baseline** (before on-camera commits) | Broken Postgres health port (`5433`) | Service **postgres** unhealthy | **Usually no** — job stops before `npm run test:integration` |
| **After CI-only fix** (first on-camera commit) | Health port aligned (`5432`) | **Run npm run test:integration** | **Yes** — expand that step and search the log |

## Click path (Chrome)

1. Open the PR → tab **Checks**
2. Click the newest workflow run named **ci** (timestamp matches your **CI-only** push)
3. Left sidebar → job **integration** (not lint or unit)
4. Confirm **postgres** / **Initialize containers** looks healthy on this run
5. Find step **Run npm run test:integration** → click **▸** to expand
6. **⌘F** in the log: `401`, `invalid_signature`, or `AssertionError`

Expect something like: expected status **202**, received **401** (see `tests/integration/webhook.test.js`).

If the step body is empty, use **View raw logs** on the job and search again.

## If the latest run is all green

You already pushed the webhook fix. Open an **older** run from the list (between CI fix and webhook fix), or narrate while showing the integration test file.

## Prep script (off camera)

```bash
./scripts/prepare-take5-recording.sh fix/webhook-ci-take5   # or take6 branch name
git push -u origin fix/webhook-ci-take5
```

Before **TaskRecorder**: `df -h /` — keep **≥10 GB** free; a full disk can produce an MP4 without `moov`.