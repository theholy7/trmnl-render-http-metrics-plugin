# frozen_string_literal: true

require_relative 'helper'

RSpec.describe 'Render Requests' do
  let(:mocks) { { RENDER_URL => RENDER_ANSWER } }
  let(:custom_fields) { FIELDS }

  it_behaves_like 'a publishable recipe'
end
