# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "suitecrm-ruby"
require "vcr"
require "webmock/rspec"

VCR.configure do |config|
  config.cassette_library_dir = "fixtures/vcr_cassettes"
  config.hook_into :webmock
  # The specs stub the token endpoint, so cassettes never record the credentials.
  config.ignore_request { |request| request.uri == ENV.fetch("TOKEN_URL") }
  config.filter_sensitive_data("<AUTHORIZATION>") do |interaction|
    interaction.request.headers["Authorization"]&.first
  end
end

module TokenHelpers
  def token_for(expires_in: 3600)
    JWT.encode({ exp: Time.now.to_i + expires_in }, nil, "none")
  end

  def stub_token_request(token: token_for)
    stub_request(:post, ENV.fetch("TOKEN_URL")).to_return(body: { access_token: token }.to_json)
  end
end

RSpec.configure do |config|
  config.include TokenHelpers

  config.before do
    SuiteCRM.reset
    SuiteCRM.configure do |suitecrm|
      suitecrm.api_url = ENV.fetch("API_URL")
      suitecrm.token_url = ENV.fetch("TOKEN_URL")
      suitecrm.client_id = ENV.fetch("CLIENT_ID")
      suitecrm.client_secret = ENV.fetch("CLIENT_SECRET")
    end
    stub_token_request
  end
end
