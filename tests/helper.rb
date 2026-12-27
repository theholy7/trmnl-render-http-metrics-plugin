# frozen_string_literal: true

require 'time'
require 'uri'

RENDER_URL = 'https://api.render.com/v1/metrics/http-requests?*'
FIELDS = { render_api_key: 'rnd_test', service_id: 'srv-test', time_range: 10_080, status_filter: 'all' }.freeze

def series(status, values, start, step)
  { labels: [{ field: 'resource', value: 'srv-test' }, { field: 'statusCode', value: status }], unit: 'unitless',
    values: values.each_with_index.map { |value, i| { timestamp: (start + (i * step)).iso8601, value: } } }
end

# Answers like Render: 30 bars from the startTime and resolution in the request.
RENDER_ANSWER = lambda do |request|
  query = URI.decode_www_form(URI(request[:url]).query).to_h
  start = Time.parse(query['startTime']).utc
  step = query['resolutionSeconds'].to_i
  { json: [series('200', Array.new(30) { |i| 1000 + (i * 40) }, start, step),
           series('404', Array.new(30, 10), start, step),
           series('502', [5, 7], start, step)] }
end
