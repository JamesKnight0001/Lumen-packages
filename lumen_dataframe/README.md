# Lumen DataFrame (`lumen_dataframe`) v0.1.0

Professional pure-Lumen columnar **`Series` & `DataFrame`** analytics library modeled after **Pandas 2.x** and **Polars 1.x** — **zero external dependencies**, strictly organized across **18 single-responsibility modules** (all ≤ 735 lines), verified across `interp`, `vm`, `llvm`, and `asm`, and cross-verified directly against Python **`pandas 2.3.3`**, **`polars 1.36.1`**, and **`pyarrow 23.0.0`** (including two-way binary **Apache Parquet** interoperability).

## Reference & License

- **Reference semantics:** Pandas `2.3.3` (BSD-3-Clause) and Polars `1.36.1` (MIT) / Apache Parquet format (Apache-2.0), verified locally on Python `3.11.0` with `pyarrow 23.0.0`.
- **License:** MIT — see [LICENSE](LICENSE). Pure Lumen using only stdlib (`math`, `tensor`, `regex`, `bytes`, `bits`, `json`, `encoding`, `sqlite`, `compress`, `fs`).

## Quick Start

```lumen
import lumen_dataframe as df

fn main():
    let sales = df.read_csv("region,product,rev\nNorth,Widget,234.0\nSouth,Gadget,360.0\nNorth,Gadget,270.0\n")
    let lf = df.lazy(sales)
    lf = df.lf_filter(lf, df.e_ge(df.e_col("rev"), 250.0))
    lf = df.lf_group_by_agg(lf, ["region"], {"total": ["rev", "sum"], "n": ["product", "count"]})
    print(df.explain(lf, true))
    print(df.to_string(df.collect(lf, true), 10, 28, 2, true, true))
```

Run checks, tests, and demo:

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm
```

## Architecture (18 Modules, Acyclic DAG)

| Module | Role |
| --- | --- |
| `src/calendar.lm` | Exact Howard Hinnant proleptic Gregorian calendar, ISO-8601/RFC 3339 parsing, ISO week, date/datetime/duration formatters. |
| `src/schema.lm` | 10 nullable dtypes (`i64`, `f64`, `bool`, `str`, `datetime`, `date`, `duration`, `categorical`, `list`, `object`), inference, casting, total ordering, unambiguous hash keys, hostile-input bounds. |
| `src/index.lm` | Compact O(1)-memory `RangeIndex`, labeled `Index` (with O(1) hash lookup), `MultiIndex`, set ops (`union`/`intersection`/`difference`), monotonicity checks. |
| `src/series.lm` | Arrow/Polars-style validity-bitmap `Series` (null distinct from `NaN`), indexing (`iloc`/`get`/`slice`/`take`/`filter`/`where`/`clip`), `dropna`/`fillna`/`fill_nan`/`ffill`/`bfill`/`interpolate`. |
| `src/series_ops.lm` | Null-propagating arithmetic (`tensor.nd_*` fast path for dense numeric columns ≥ 64 rows), math ufuncs, comparisons, logic, stable O(n log n) merge sort, `unique`/`duplicated`/`rank` (5 methods)/`searchsorted`. |
| `src/series_stats.lm` | `sum`/`prod`/`mean`/`var`/`std`/`sem`/unbiased `skew`/`kurt`, `quantile` (5 interpolation methods), `median`/`mode`/`describe`/`value_counts`, `cov`/`corr` (`pearson`/`spearman`/`kendall`)/`autocorr`, `cumsum`/`cumprod`/`cummin`/`cummax`/`shift`/`diff`/`pct_change`/`cut`/`qcut`. |
| `src/acc_str.lm` | `.str` namespace: case, trim, prefix/suffix, literal & regex `contains`/`count`/`replace`/`extract`/`extract_all`/`split`, `join`, `slice`, `pad`, `zfill`, `cat`, `isdigit`/`isalpha`/`isalnum`/`isspace`, `str_to_date`/`str_to_datetime`. |
| `src/acc_dt_cat.lm` | `.dt` (`year`..`millisecond`, `dayofweek`, `weekday_iso`, `week`, `quarter`, `days_in_month`, `is_month_end`, `is_leap_year`, `strftime`, `dt_floor`, `dt_sub`, `dt_tz_convert_offset`, `date_range` incl. `B` business days) & `.cat` (`categories`, `codes`, `add`/`rename`/`remove_unused`/`reorder`). |
| `src/dataframe.lm` | Construction (`from_columns`/`from_rows`/`from_records`/`from_series_list`), inspection (`shape`/`dtypes`/`nbytes`/`null_counts`), `select`/`drop`/`rename`/`with_column`/`insert_col`, `set_index`/`reset_index`, `iloc`/`loc`/`at`/`iat`/`filter_mask`/`sample`. |
| `src/df_ops.lm` | Type-specialized multi-key stable `sort_values`, `sort_index`, `nlargest`/`nsmallest`, `duplicated`/`drop_duplicates`/`value_counts`, `dropna`/`fillna`/`ffill`/`bfill`/`cast_cols`, `describe`/`corr`/`cov`, `explode`/`unnest`/`get_dummies`/`transpose`, `to_records`/`to_dict`/`to_numeric_matrix`/`to_tensors`/`to_numpy_dict`, `equals`, FNV-1a `hash_rows`. |
| `src/groupby_window.lm` | O(n) hash `groupby` (single/multi-key, `dropna=true\|false`, `sort`, `agg`/`agg_named`/`transform`/`filter`/`head`/`tail`/`apply`), SQL/Polars `window_over` (`row_number`/`rank`/`dense_rank`/`percent_rank`/`cume_dist`/`ntile`/`lag`/`lead`/`first_value`/`last_value`/`cumsum`), O(n) sliding `rolling`, `expanding`, exact Pandas `ewm_mean`/`ewm_var`/`ewm_std`, `resample` & `resample_ohlc`. |
| `src/joins_reshape.lm` | `merge` (`inner`, `left`, `right`, `outer`, `cross`, `semi`, `anti`, composite keys, `suffixes`, `indicator`, `validate`, `nulls_equal`), `merge_asof` (`backward`/`forward`/`nearest`, `by`, `tolerance`), `concat`, `melt`, `pivot`, `pivot_table` (`margins`), `crosstab`, `compare`, `update_df`. |
| `src/expr_lazy.lm` | Polars-style expression AST (`e_col`/`e_lit`/`e_when`/`e_str_*`/`e_dt_*`/`e_cast`/`e_fill_null`), safe recursive-descent `query()` & `eval_col()` parser (zero `eval`), `LazyFrame` (`lazy`/`scan_csv`/`scan_parquet`) with **predicate pushdown, projection pushdown, and constant folding**, `explain`, and `collect`. |
| `src/io_text.lm` | RFC 4180 CSV/TSV parser & writer (BOM strip, embedded newlines, escaped quotes, comments, `usecols`, `nrows`, `skiprows`, `parse_dates`, `dtypes_map`), `read_csv_glob`, JSON/NDJSON (`records`/`columns`/`split`/`index`), `json_normalize`, SQLite (`read_sql_query`/`read_sql_table`/`to_sql` with identifier quoting + transactions + `?` params, `to_sql_script`), MsgPack lossless binary snapshot. |
| `src/parquet_codec.lm` | Pure-Lumen Thrift Compact Protocol encoder/decoder, **pure-Lumen Snappy raw block decompressor**, GZIP (`compress.gzip`/`gunzip_max`), and hybrid RLE/bit-packed codec. |
| `src/io_parquet.lm` | Spec-compliant Apache Parquet v1 reader/writer (`UNCOMPRESSED`/`GZIP`/`SNAPPY` decode; `UNCOMPRESSED`/`GZIP` encode), `PLAIN` + `RLE_DICTIONARY`/`PLAIN_DICTIONARY` decode, `BOOLEAN`/`INT32`/`INT64`/`FLOAT`/`DOUBLE`/`BYTE_ARRAY` (UTF-8)/`DATE`/`TIMESTAMP_MILLIS`/`TIMESTAMP_MICROS`, column projection, `parquet_metadata`. |
| `src/format_plot.lm` | Polars-style ASCII/Unicode box formatter (`to_string`), `glimpse`, `info_str`, `to_html` + `read_html`, `to_markdown`, `to_latex` (`booktabs`), and zero-dep `lumen_plot` data bridges (`to_plot_xy`, `to_plot_categories`). |
| `src/lib.lm` | Unified public facade re-exporting all 17 modules. |

## Verification & Cross-Check

- **Exact `pandas 2.3.3` ground truth** verified in [core_analytics_test.lm](tests/core_analytics_test.lm): `sum`/`mean`/`median`/`var`/`std`/`skew`/`kurt`/`sem`, 5-method `quantile`, 5-method `rank`, `pearson`/`spearman`/`kendall` `corr`, `cov`, `ewm_mean` (`adjust=True/False`, `ignore_na=True`), `ewm_var`, `rolling` (trailing & centered), `expanding` `std`, `groupby(dropna=False)`, `merge_asof` (`backward`/`forward`/`nearest`+`tolerance`), `pivot_table(margins=True)`, and `dt` calendar attributes (`dayofweek`, ISO week, `quarter`, `days_in_month`, `is_month_end`).
- **Two-way binary Apache Parquet interop:**
  - Read 6/6 real external files byte-exact: `pyarrow 23.0.0` (`plain_none`, `plain_gzip`, `dict_snappy`, `temporal` with `date32` + `timestamp[ms]`) and `polars 1.36.1` (`polars_snappy`, `polars_gzip`).
  - Wrote `lumen_none.parquet`, `lumen_gzip.parquet`, and `lumen_alltypes.parquet` (`i64`, `f64`, `bool`, `str`, `date32`, `timestamp[ms, tz=UTC]`) — all read back cleanly by `pyarrow 23.0.0`, `polars 1.36.1`, and `pandas 2.3.3`.
- **All-backend suite:** `lumen test --all-backends` across `interp`, `vm`, `llvm`, and `asm`.

## Performance (Native LLVM `-O3` vs Pandas `2.3.3` & Polars `1.36.1`)

Measured on Windows (`Lumen 0.90.0` `--backend llvm -O3` on 10,000 rows / 5,000×5,000 join; note Polars incurs ~5–22 ms thread-pool wakeup overhead at 10k rows):

| Operation | `lumen_dataframe` v0.1.0 | Pandas `2.3.3` | Polars `1.36.1` |
| --- | ---: | ---: | ---: |
| `series_add 10k` (`tensor.nd_*`) | `0.996 ms` | `0.085 ms` | `0.020 ms` |
| `ewm_mean 10k` | `7.602 ms` | `0.215 ms` | `0.251 ms` |
| `rolling(20) mean 10k` (O(n)) | `9.993 ms` | `0.631 ms` | `0.271 ms` |
| `groupby sum 10k / 50g` | `52.117 ms` | `1.959 ms` | `22.758 ms` |
| `sort_values 10k` | `63.310 ms` | `1.940 ms` | `5.389 ms` |
| `merge inner 5k×5k` | `98.705 ms` | `3.944 ms` | `7.611 ms` |
| `parquet_encode 10k` (NONE, 228 KB) | `88.809 ms` | — | — |
| `parquet_decode 10k` (NONE) | `71.727 ms` | — | — |

## Not supported

- **Operator overloading (`df["a"]`, `s1 + s2`, `s1 > 5`):** Lumen uses explicit functions (`df.col`, `df.s_add`, `df.s_gt`) or expression/query APIs (`df.query`, `df.e_col`).
- **ZSTD-compressed Parquet pages (codec 6):** On Lumen `0.90.0`, stdlib `compress.zstd_decompress` only supports stored blocks and rejects compressed blocks from Polars/PyArrow default ZSTD writes; `parquet_codec.lm` raises an explicit message directing callers to `snappy`, `gzip`, or `uncompressed`.
- **Parquet DataPage v2 (`page_type == 3`), nested struct/list/map Parquet columns, `INT96`, `DECIMAL`/`FIXED_LEN_BYTE_ARRAY`, and `SNAPPY`/`ZSTD` Parquet *writing*:** Writer emits flat nullable `DATA_PAGE` v1 with `UNCOMPRESSED` or `GZIP` compression.
- **Excel (`.xlsx`), Feather/Arrow IPC, HDF5, ORC, Avro, and PostgreSQL/MySQL drivers** (SQLite is built in; `postgres` is a separate package in this registry).
- **IANA named DST timezones (`America/New_York`) and sub-millisecond (`ns`/`us`) datetime precision:** Datetimes store UTC milliseconds with fixed offset conversion (`dt_tz_convert_offset`).
- **Multi-threaded / SIMD-vectorized hash joins, streaming out-of-core execution, and `rolling` O(n) monotonic deque for `min`/`max` (`sum`/`mean`/`count` use O(n) sliding window).**
- **Direct hard dependency on `lumen_plot` or `lumen_numpy`:** Zero external dependencies (avoids `0.90.0` transitive path-dep issues); provides `to_plot_xy`, `to_plot_categories`, `to_tensors`, `to_numeric_matrix`, and `to_numpy_dict` bridges instead.
