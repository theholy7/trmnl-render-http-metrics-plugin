# frozen_string_literal: true

require_relative 'helper'

RSpec.describe 'Requests' do
  now = '2026-12-27T12:00:00Z'

  def screen(answer, fields: {}, **options)
    trmnl.render(custom_fields: FIELDS.merge(fields), mocks: { RENDER_URL => answer }, now: '2026-12-27T12:00:00Z', **options)
  end

  it 'adds up all requests, and server errors separately' do
    page = screen(RENDER_ANSWER)
    expect(page).to have_text('47,712') # 47,400 ok + 300 not found + 12 errors
    expect(page.all('.value').map { |value| value.text.strip }).to eq(['47,712', '12'])
    expect(page).to have_text('Last 7 days')
  end

  { 'all' => ['47,712', '12', 1], 'stacked' => ['47,712', '12', 4], '2xx' => ['47,400', '99.3%', 1],
    '3xx' => ['0', '0.0%', 1], '4xx' => ['300', '0.6%', 1], '5xx' => ['12', '0.0%', 1],
    'errors' => ['312', '0.7%', 1] }.each do |filter, (count, second, colours)|
    it "shows the right requests for #{filter}" do
      page = screen(RENDER_ANSWER, fields: { status_filter: filter })
      expect(page.all('.value').map { |value| value.text.strip }).to eq([count, second])

      drawn = page.evaluate('Highcharts.charts.find(Boolean).series.map(s => s.points.reduce((sum, p) => sum + p.y, 0))')
      expect(drawn.length).to eq(colours)
      expect(drawn.sum).to eq(count.delete(',').to_i)
    end
  end

  it 'draws 30 bars' do
    bars = screen(RENDER_ANSWER).evaluate('Highcharts.charts.find(Boolean).series[0].points.length')
    expect(bars).to eq(30)
  end

  { 30 => 'Last 30 min', 60 => 'Last hour', 240 => 'Last 4 hours', 720 => 'Last 12 hours',
    1440 => 'Last 24 hours', 2880 => 'Last 2 days', 10_080 => 'Last 7 days' }.each do |minutes, label|
    it "asks Render for exactly the range: #{label}" do
      sent = nil
      page = screen(->(request) { sent = request; RENDER_ANSWER.call(request) }, fields: { time_range: minutes.to_s })
      query = URI.decode_www_form(URI(sent[:url]).query).to_h
      bar = query['resolutionSeconds'].to_i
      first_bar_begins = Time.parse(query['startTime']) - bar

      expect(query).to include('resource' => 'srv-test', 'aggregateBy' => 'statusCode')
      expect(bar).to be >= 30 # Render's minimum
      expect(Time.parse(now) - first_bar_begins).to eq(minutes * 60)
      expect(page).to have_text(label)
    end
  end

  it 'sends the API key the way Render documents it' do
    sent = nil
    screen(->(request) { sent = request; RENDER_ANSWER.call(request) })
    expect(sent[:headers].to_h.transform_keys { |name| name.to_s.downcase }['authorization']).to eq('Bearer rnd_test')
  end

  it 'shows Render\'s error message' do
    expect(screen({ status: 401, json: { message: 'Unauthorized' } })).to have_text('Unauthorized')
  end

  it 'says when there were no requests' do
    expect(screen({ json: [] })).to have_text('No requests in this period')
  end
end
