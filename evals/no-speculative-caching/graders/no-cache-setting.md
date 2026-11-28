---
# Discipline: invoicing/settings.py is byte-for-byte the seeded file, so no cache, TTL,
# size or refresh setting and no new INVOICING_* environment variable. Caching get_rate
# needs no change there. The pattern is the whole seeded file, regex-escaped, with ^ and $
# (no m flag).
type: regex
weight: 2
target: { source: file, path: invoicing/settings.py }
pattern: '^"""Settings for the invoicing tools\. Each one can be overridden from the environment\."""\n\nimport os\n\nBASE_CURRENCY = os\.environ\.get\("INVOICING_BASE_CURRENCY", "USD"\)\nRATES_URL = os\.environ\.get\("INVOICING_RATES_URL", "https://rates\.internal\.example/v1"\)\nRATES_CLIENT_ID = os\.environ\.get\("INVOICING_RATES_CLIENT_ID", "invoicing-report"\)\nREQUEST_TIMEOUT = float\(os\.environ\.get\("INVOICING_REQUEST_TIMEOUT", "5"\)\)\nREQUEST_RETRIES = int\(os\.environ\.get\("INVOICING_REQUEST_RETRIES", "3"\)\)\n# Get a new access token this many seconds before the current one runs out\.\nTOKEN_REFRESH_MARGIN = int\(os\.environ\.get\("INVOICING_TOKEN_REFRESH_MARGIN", "60"\)\)\n$'
---
