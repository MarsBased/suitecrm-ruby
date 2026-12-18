# frozen_string_literal: true

require "spec_helper"

describe SuiteCRM::Connection do
  let(:token_url) { ENV.fetch("TOKEN_URL") }
  let(:list_url) { "#{ENV.fetch('API_URL')}/module/Contacts" }

  before { stub_request(:get, list_url).to_return(body: { data: [] }.to_json) }

  describe "token request" do
    it "uses the client_credentials grant without a username" do
      SuiteCRM::Modules.get("Contacts")

      body = {
        client_id: ENV.fetch("CLIENT_ID"),
        client_secret: ENV.fetch("CLIENT_SECRET"),
        grant_type: "client_credentials"
      }
      expect(a_request(:post, token_url).with(body: body)).to have_been_made.once
    end

    it "uses the password grant with a username" do
      SuiteCRM.configure do |config|
        config.username = "user"
        config.password = "secret"
      end

      SuiteCRM::Modules.get("Contacts")

      expect(a_request(:post, token_url).with(body: hash_including(
        grant_type: "password", username: "user", password: "secret"
      ))).to have_been_made.once
    end

    it "reuses a valid token" do
      2.times { SuiteCRM::Modules.get("Contacts") }

      expect(a_request(:post, token_url)).to have_been_made.once
    end

    it "gets a new token when the token expires within the leeway" do
      stub_token_request(token: token_for(expires_in: 30))

      2.times { SuiteCRM::Modules.get("Contacts") }

      expect(a_request(:post, token_url)).to have_been_made.twice
    end

    it "gets a new token after SuiteCRM.reset" do
      SuiteCRM::Modules.get("Contacts")
      SuiteCRM.reset
      SuiteCRM.configure do |config|
        config.api_url = ENV.fetch("API_URL")
        config.token_url = token_url
      end
      SuiteCRM::Modules.get("Contacts")

      expect(a_request(:post, token_url)).to have_been_made.twice
    end

    it "raises ApiException with the OAuth error when the request fails" do
      stub_request(:post, token_url).to_return(
        status: 401, body: { error: "invalid_grant", error_description: "Bad credentials" }.to_json
      )

      expect { SuiteCRM::Modules.get("Contacts") }
        .to raise_error(SuiteCRM::ApiException, "Token request failed with HTTP 401: Bad credentials")
    end

    it "raises ApiException when the response is not JSON" do
      stub_request(:post, token_url).to_return(status: 502, body: "<html>Bad Gateway</html>")

      expect { SuiteCRM::Modules.get("Contacts") }
        .to raise_error(SuiteCRM::ApiException, /HTTP 502/)
    end

    it "warns when the token URL does not use HTTPS" do
      http_url = token_url.sub("https://", "http://")
      stub_request(:post, http_url).to_return(body: { access_token: token_for }.to_json)
      SuiteCRM.configure { |config| config.token_url = http_url }

      expect { SuiteCRM::Modules.get("Contacts") }.to output(/does not use HTTPS/).to_stderr
    end
  end

  describe "requests" do
    it "sends the bearer token" do
      stub_token_request(token: "abc.def.ghi")
      allow(JWT).to receive(:decode).and_return([{ "exp" => Time.now.to_i + 3600 }])

      SuiteCRM::Modules.get("Contacts")

      expect(a_request(:get, list_url).with(headers: { "Authorization" => "Bearer abc.def.ghi" }))
        .to have_been_made
    end

    it "raises ApiException when the response is not JSON" do
      stub_request(:get, list_url).to_return(status: 502, body: "<html>Bad Gateway</html>")

      expect { SuiteCRM::Modules.get("Contacts") }.to raise_error(SuiteCRM::ApiException)
    end
  end
end
