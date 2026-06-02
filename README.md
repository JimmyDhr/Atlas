# ATLAS

**ATLAS** is an experimental metric-regularized 24-hour movement phenotype layer.

Core separation:

```text
Universal Accel / raw-processing backend
  -> standardized metric panel
  -> ATLAS regularization layer
  -> ATLAS scores, bands, day indices, episodes, validity reports
```

## What ATLAS is

ATLAS starts where metric computation ends. It maps source movement metrics into a common ATLAS index space:

```text
MIMS_60s_wrist    -> ATLAS score
ENMO_60s_wrist    -> ATLAS score
counts_60s_wrist  -> ATLAS score
MAD_60s_wrist     -> ATLAS score
AI_60s_wrist      -> ATLAS score
```

First alpha scope:

```text
same epoch
same location
different metric in
same ATLAS score space out
```

## What ATLAS is not

ATLAS should not duplicate Universal Accel.

- Universal Accel: raw ingestion, timestamp repair, calibration, epoching, metric computation.
- ATLAS: metric regularization, ATLAS score construction, 24-hour indices, validity flags, phenotype summaries.

## Input modes

### Metric-panel mode

Use this when you already have a standardized metric table.

Required columns:

```text
id
time
metric_name
metric_value
epoch_sec
location
```

Optional:

```text
wear_flag
day_date
```

### Raw-folder mode

Use this when the user points ATLAS to raw files. ATLAS should call a Universal Accel backend function, then consume the resulting standardized metric panel.

```r
atlas_run(
  input_path = "path/to/raw_folder",
  input_mode = "raw_folder",
  ua_runner = your_universalaccel_function,
  ua_args = list(...)
)
```

The `ua_runner` must return either a data.frame/data.table with the required metric-panel columns, or a file path to a CSV containing those columns.

## Quick start

```r
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_path = "inst/extdata/example_metric_panel.csv",
  input_mode = "metric_panel",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs",
  day_tz = "America/Chicago"
)

res$validity
head(res$day)
```

Or run:

```r
source("scripts/01_run_atlas_metric_panel_example.R")
```

## Output files

```text
outputs/epoch_atlas.csv
outputs/day_atlas.csv
outputs/episodes_atlas.csv
outputs/validity_report.csv
```

## Development principle

Do not make ATLAS another metric factory. ATLAS should produce metric-regularized indices:

```text
atlas_score
atlas_z
atlas_band
atlas_volume
atlas_distribution_gradient
atlas_mx_*
atlas_upper_tail_*
atlas_validity
```
