# Measurement files

Keep the [benchmark summary](benchmark.md) in the study README. Document repeated raw formats in a local `schema.md` linked from that report. Reuse an existing schema when the format is identical.

| Describe | Include |
| --- | --- |
| Identity | Filename, what one record represents, run or sample identifiers and source tool |
| Fields | Ordered CSV header or JSON properties, types, units, valid codes and optional fields |
| Interpretation | Missing values, denominators, overlapping samples and consistency checks |
| Changes | Link the earlier format and identify the first run using the changed one |

Use UTF-8. Preserve original field names and case. In the V1 benchmarks, CSV labels are text, counts are integers and empty cells indicate missing or inapplicable values. Keep zero distinct from missing data. Save new runs separately. Preserve tool logs verbatim alongside their run after checking for private data.

See the [bot data](../../../v1/docs/v1.0/research/bot-play/schema.md) and [web audit data](../../../v1/docs/v1.0/research/web-audit/schema.md) for examples.
