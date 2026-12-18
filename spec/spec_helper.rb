$LOAD_PATH.unshift File.expand_path("../../lib", __FILE__)

require "suitecrm-ruby"
require "vcr"
require "webmock/rspec"

VCR.configure do |config|
  config.cassette_library_dir = "fixtures/vcr_cassettes"
  config.hook_into :webmock
  # The tokens in the cassettes are expired. The stub below gives a valid token to each request.
  config.ignore_request { |request| request.uri == ENV.fetch("TOKEN_URL") }
end

RSpec.configure do |config|
  config.before do
    token = JWT.encode({ exp: Time.now.to_i + 3600 }, nil, "none")
    stub_request(:post, ENV.fetch("TOKEN_URL")).to_return(body: { access_token: token }.to_json)
  end
end
