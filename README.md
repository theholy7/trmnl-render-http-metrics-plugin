# Render Requests for TRMNL

Shows a Render service's HTTP requests on a TRMNL screen: the total, server errors (5xx) and a bar chart, with dropdowns for the time range and which status codes to show.

## Preview

Needs Docker. In zsh:

```sh
read -s "RENDER_API_KEY?Key: "; export RENDER_API_KEY
export RENDER_SERVICE_ID=srv-xxxx
bin/preview          # http://localhost:4567
```

Try other options in the preview page's form, which saves them to `.trmnlp.yml`. After changing the time range, open http://localhost:4567/poll to fetch new data.

## Check and upload

```sh
bin/trmnlp lint
bin/trmnlp test
bin/trmnlp login
bin/trmnlp push
```

## Files

- `src/settings.yml`: form fields, including the dropdown, and the polling URL
- `src/shared.liquid`: totals, chart and layout
- `src/full.liquid` and the other three layouts: number size and chart detail
- `.trmnlp.yml`: local preview settings
