# Dynamics and Control for Biomechanics

Mathematical and computational foundations for dynamical systems, control and biomechanics: ten
modules with videos, readings and matched MATLAB and Python activities.

Status: prototype for review. Modules 1 (linear algebra), 2 (differential equations) and 5
(gait templates) are complete; the other modules are in preparation.

## Layout

| Path | Contents |
|---|---|
| `index.qmd`, `about.qmd`, `modules/` | Pages written by hand |
| `answer-keys.qmd`, `_includes/` | Generated page parts (FAQ entries, download tables, reading lists, course map) |
| `code/matlab/`, `code/python/` | Fill-in templates (`student/`), answer keys (`complete/`), figure style helpers, Colab notebooks |
| `code/zips/` | One zip per module |
| `figures/` | Example figures, one folder per module |
| `_data/readings.csv` | Every reference with its DOI, open-access location and the date it was verified |
| `_data/modules.csv` | Title, page and goal of each module (source of the course map) |

## Build

The site is built with [Quarto](https://quarto.org) (tested with version 1.11.9):

```
quarto preview     # live preview in the browser
quarto render      # writes the site to _site/
```

Every push to `main` renders the site and publishes it to GitHub Pages (`.github/workflows/publish.yml`):
https://madaley.github.io/dynamics-control-biomechanics/

## Licenses

- Code (`code/`): MIT, see `LICENSE`.
- Text, figures and other course material: CC BY-NC-SA 4.0, see `LICENSE-CONTENT`.
