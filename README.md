# Learning CI/CD with an R regression pipeline

<!-- After Step 3, replace YOUR-USER/YOUR-REPO to get a live status badge -->
![CI-CD](https://github.com/YOUR-USER/YOUR-REPO/actions/workflows/ci-cd.yml/badge.svg)

A small machine-learning project that you use as a training ground for CI/CD with
GitHub Actions. The ML is deliberately simple so that all your attention goes to
the automation.

**The problem (regression):** predict log10(zinc) in floodplain topsoils along the
river Meuse from distance to the river, elevation, organic matter, flooding
frequency, soil type, lime class and coordinates. The data is the classic `meuse`
dataset that ships with the {sp} package, so the CI machine never has to download
anything. A linear regression is the baseline; a random forest ({ranger}) is the ML
model.

---

## What CI/CD means in this project

| Term | Plain meaning | Where it lives here |
|---|---|---|
| **CI** (Continuous Integration) | Every time you push code, a clean computer checks that it still works. | Job `check` in `.github/workflows/ci-cd.yml` |
| **CD** (Continuous Deployment) | If the checks pass on `main`, the result is published automatically. | Job `deploy`: publishes the report to GitHub Pages |
| **Workflow** | A recipe file that tells GitHub what to run and when. | `.github/workflows/ci-cd.yml` |
| **Runner** | The fresh virtual machine that runs the recipe. | `runs-on: ubuntu-latest` |
| **Quality gate** | A test that blocks deployment when the model gets worse. | `tests/testthat/test-model.R` |
| **Artifact** | Files saved from a run that you can download. | `model-outputs` (metrics, plots, report) |

What happens on every push:

```
push ──► lint ──► run pipeline ──► tests ──► render report ──┐
                                                             │  only on main,
                                                             └─► deploy to GitHub Pages
         any red step stops everything after it ──────────────  only if all green
```

## Project layout

```
R/01_prepare_data.R     load meuse, clean, 80/20 split   -> data/
R/02_train_model.R      fit linear model + random forest -> outputs/
R/03_evaluate_model.R   RMSE, R2, plot on the test set   -> outputs/
run_pipeline.R          runs the three scripts in order
run_tests.R             runs everything in tests/testthat/
run_lint.R              code style check (settings in .lintr)
render_report.R         report/index.Rmd -> _site/index.html
tests/testthat/         data tests + model quality gate
DESCRIPTION             list of packages GitHub must install
.github/workflows/      the CI/CD recipe
```

The four `run_*.R` / `render_report.R` scripts are the *only* things the workflow
calls. That is a key habit: **CI should run the same commands you run locally.**

---

## Step 1: Run it on your laptop

Install the packages once:

```r
install.packages(c("sp", "ranger", "ggplot2", "here", "testthat",
                   "lintr", "rmarkdown", "knitr"))
```

Then, from the project folder (in a terminal, or RStudio's Terminal tab):

```bash
Rscript run_lint.R
Rscript run_pipeline.R
Rscript run_tests.R
Rscript render_report.R
```

Open `_site/index.html` in a browser. You should see a random forest R² of about
0.82 against 0.64 for the linear model, and 18 passing tests.

## Step 2: Put it on GitHub

1. Create a new **public** repository on github.com (GitHub Pages on private repos
   needs a paid plan). Don't add a README there; you already have one.
2. In the project folder:

   ```bash
   git init
   git add .
   git commit -m "First version of the pipeline"
   git branch -M main
   git remote add origin https://github.com/YOUR-USER/YOUR-REPO.git
   git push -u origin main
   ```

## Step 3: Switch on GitHub Pages (once)

Repository → **Settings → Pages → Build and deployment → Source: GitHub Actions**.

Without this the `deploy` job fails, which makes a good first error to read if you
skip it.

## Step 4: Watch your first run

Go to the **Actions** tab. Click the run, then the `check` job, and expand each
step to see the same output you saw locally. The first run takes about 5–8 minutes
because packages get installed; later runs are faster thanks to the cache.

When `deploy` turns green, its box shows the URL of your live report
(`https://YOUR-USER.github.io/YOUR-REPO/`). The top of the report shows which
commit built it, which lets you see CD working.

Now fix the badge line at the top of this README, commit and push.

---

## Exercises: learn by breaking things

Do these in order. Each one teaches one idea. For each: push, watch the Actions
tab, read the red log, fix, push again.

### Exercise 1: A style failure (CI catches sloppy code)
In `R/01_prepare_data.R` add a line `x=1` (no spaces around `=`). Push.
→ **Lint the code** fails, and nothing after it runs. Read the log: lintr tells you
the file, the line and the rule. Remove the line and push again.

### Exercise 2: A model regression (the quality gate)
In `R/02_train_model.R`, cripple the random forest: change `num.trees = 500` to
`num.trees = 1` and remove `dist + elev` from the formula. Push.
→ **Run the tests** fails on "random forest explains at least 70 %…", and
`deploy` is **skipped**, so your live report still shows the old, good model.
This is the core idea of CD: *only verified results get published.*

### Exercise 3: Work on a branch with a pull request
```bash
git checkout -b try-more-trees
# change num.trees to 1000
git commit -am "Try 1000 trees"
git push -u origin try-more-trees
```
Open a pull request on GitHub. The checks run and show up **on the PR page**.
`deploy` does not run, because it's not `main`. Merge the PR → a new run on `main`
→ the report is redeployed.

### Exercise 4: Protect main
Settings → Branches → add a rule (or "ruleset") for `main`: *Require status checks
to pass* → select `check`. Now GitHub won't let anyone merge a PR whose checks are
red. This is how teams use CI in practice.

### Exercise 5: Download an artifact
Open any run → scroll to **Artifacts** → download `model-outputs`. You get the
exact metrics, plots and report from that run, which is handy for reproducibility
and for debugging a run that failed (it's saved even on failure).

### Exercise 6: Write your own test
Add a test to `tests/testthat/test-data.R`, for example that elevation is between
4 and 11 m, or that the test set holds about 20 % of the rows. Make it fail on
purpose first, then make it pass.

### Exercise 7: Run on Windows and macOS too (a matrix)
In the `check` job, replace `runs-on: ubuntu-latest` with:
```yaml
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest, macos-latest]
```
One push now gives three parallel runs. (Tip: the Pages upload step should then
only run on one OS. Add `&& matrix.os == 'ubuntu-latest'` to its `if:`.)

### Exercise 8: Run on a schedule
Add under `on:`
```yaml
  schedule:
    - cron: "0 6 * * 1"   # every Monday 06:00 UTC
```
Nothing in your code changed, but CRAN packages did. A weekly run tells you early
when a package update breaks your analysis.

### Exercise 9: Pin package versions with {renv} (intermediate)
Right now CI installs the *latest* packages, so results can drift. Run
`renv::init()` locally, commit `renv.lock`, and in the workflow replace the
"Install R packages" step with `uses: r-lib/actions/setup-renv@v2`. Now CI uses
exactly your versions.

### Exercise 10: Stretch goal for a soil scientist
Swap the random 80/20 split for **spatial cross-validation** (e.g. blocks of
coordinates) and see whether the R² ≥ 0.70 gate still holds. If it doesn't, you've
just learned why the gate threshold is a scientific decision, not a technical one.

---

## When a run fails: a checklist

1. Click the red step and read the **last** lines of its log first.
2. Can you reproduce it locally with the same `Rscript …` command?
3. "There is no package called …" means you need to add it to `DESCRIPTION` under `Imports:`.
4. Works locally but not on CI? Usually a file path, a file you forgot to commit,
   or a file listed in `.gitignore`.
5. `deploy` fails with a Pages error: check Step 3 (Source = GitHub Actions).
