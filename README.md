# ATLAS

**ATLAS** is an experimental metric-regularized 24-hour movement phenotype layer.

This shell is designed to be merged into an existing `atlas/` GitHub repository.

## Core idea

ATLAS should not duplicate Universal Accel. ATLAS should route raw data through a backend such as Universal Accel, receive a standardized metric panel, and then produce ATLAS-native indices.

```text
raw data or metric panel
  -> ATLAS input router
  -> Universal Accel backend if raw data
  -> standardized ATLAS metric panel
  -> metric regularization
  -> ATLAS score / band
  -> distribution, fragmentation, sleep/rest, motif modules
  -> 24-hour ATLAS outputs
```

## Current alpha modules

This alpha includes runnable shells for:

1. **Backend routing**
   - `metric_panel`
   - `backend = "universalaccel"`

2. **Universal Accel adapter**
   - calls `universalaccel::accel_summaries()`
   - collects/reshapes epoch-level UA outputs into ATLAS long format

3. **Metric regularization**
   - metric-specific lookup table
   - `metric_value -> atlas_score`
   - `metric_value -> atlas_z`

4. **ATLAS movement bands**
   - Rest zone
   - Minimal movement zone
   - Light movement zone
   - Moderate movement zone
   - Vigorous movement zone
   - Peak movement zone

5. **Distribution outputs**
   - ATLAS Volume
   - ATLAS Distribution Gradient
   - ATLAS-MX: 1, 5, 30, 60 minutes
   - Upper-tail minutes

6. **Fragmentation outputs**
   - transition count/rate
   - low-movement bout counts
   - active bout counts
   - fragmentation proxy

7. **Sleep/rest alpha module**
   - sleep/rest-like context based on sustained low movement in plausible clock windows
   - not a validated sleep algorithm yet

8. **Motif alpha module**
   - structural motif probabilities:
     - rest_like
     - sleep_rest_like
     - light_ambient
     - intermittent_task_like
     - sustained_movement
     - burst_like
     - ambiguous
   - not specific behavior labels like cooking/swimming yet

9. **Validity reporting**
   - supported / limited / not supported flags

## What this alpha does not claim

The alpha sleep and motif modules are **heuristic placeholders**. They are meant to define the software architecture and output schema. They are not validated behavior-recognition algorithms.

The first serious scientific claim remains narrower:

```text
same epoch + same location + different metric in
  -> common ATLAS score space out
```

## Input contract

All routes must eventually produce this table:

```text
id
time
metric_name
metric_value
epoch_sec
location
wear_flag
```

Optional columns are allowed, but these are required.

## Quick start: metric-panel mode

```r
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_mode = "metric_panel",
  input_path = "inst/extdata/example_metric_panel.csv",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/example_metric_panel",
  day_tz = "America/Chicago"
)

res$validity
head(res$day)
```

Or:

```r
source("scripts/01_run_metric_panel_example.R")
```

## Quick start: Universal Accel backend mode

```r
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_mode = "backend",
  backend = "universalaccel",
  backend_args = list(
    raw_dir       = "C:/Users/.../raw_files",
    ua_output_dir = "C:/Users/.../ua_outputs_for_atlas",
    device        = "actigraph",
    metrics       = c("MIMS", "COUNTS", "AI", "ENMO", "MAD", "ROCAM"),
    epochs        = c(60),
    collect_epoch = 60,
    sample_rate   = 50,
    dynamic_range = c(-8, 8),
    apply_nonwear = TRUE,
    autocalibrate = TRUE,
    location      = "ndw"
  ),
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/atlas_from_raw",
  day_tz = "America/Chicago"
)
```

## Output files

```text
epoch_atlas.csv
day_atlas.csv
episodes_atlas.csv
sleep_rest_atlas.csv
validity_report.csv
```

## Development rule

If an output is still metric-specific, it belongs to Universal Accel or diagnostics.

If an output is metric-regularized and exists on the ATLAS scale, it belongs to ATLAS.
