# frozen_string_literal: true

require "faraday"
require "json"
require "jwt"
require "uri"

# HTTP client for the SuiteCRM V8 API. Gets and renews the OAuth token.
class SuiteCRM::Connection
  TIMEOUT = 5
  # Seconds before expiry when the token is renewed.
  TOKEN_LEEWAY = 60
  MUTEX = Mutex.new

  class << self
    def get(endpoint, params = {})
      request(:get, endpoint, params)
    end

    def post(endpoint, params)
      request(:post, endpoint, params)
    end

    def patch(endpoint, params)
      request(:patch, endpoint, params)
    end

    def delete(endpoint)
      request(:delete, endpoint)
    end

    # Forgets the token. The next request gets a new one with the current configuration.
    def reset!
      MUTEX.synchronize { @token = nil }
    end

    private

    # GET sends the params as a query string, such as `filter[name][eq]=Acme`, as the
    # SuiteCRM V8 docs show. The other methods send them as a JSON body.
    def request(method, endpoint, params = nil)
      response = connection.public_send(method) do |req|
        req.url endpoint
        req.headers["Content-Type"] = "application/json"
        add_params(req, method, params) unless params.nil?
      end
      JSON.parse(response.body)
    rescue SuiteCRM::ApiException
      raise
    rescue StandardError => e
      raise SuiteCRM::ApiException, e
    end

    def add_params(req, method, params)
      if method == :get
        req.params.update(params)
      else
        req.body = params.to_json
      end
    end

    def connection
      Faraday.new(url: SuiteCRM.configuration.api_url) do |faraday|
        faraday.options.timeout = TIMEOUT
        faraday.options.open_timeout = TIMEOUT
        faraday.headers["Authorization"] = "Bearer #{token}"
      end
    end

    def token
      MUTEX.synchronize do
        @token = fetch_token if @token.nil? || expired?(@token)
        @token
      end
    end

    def expired?(token)
      payload, = JWT.decode(token, nil, false)
      payload["exp"].to_i - TOKEN_LEEWAY <= Time.now.to_i
    end

    def fetch_token
      config = SuiteCRM.configuration
      warn_insecure(config.token_url)
      response = Faraday.new(request: { timeout: TIMEOUT, open_timeout: TIMEOUT })
                        .post(config.token_url, token_params(config).to_json, "Content-Type" => "application/json")
      body = parse_token_body(response.body)
      return body["access_token"] if response.success? && body["access_token"]

      raise SuiteCRM::ApiException, token_error(response.status, body)
    end

    def token_error(status, body)
      reason = body["error_description"] || body["error"] || "no access_token"
      "Token request failed with HTTP #{status}: #{reason}"
    end

    # The password grant when a username is set, otherwise client_credentials.
    def token_params(config)
      params = { client_id: config.client_id, client_secret: config.client_secret }
      if config.username.nil?
        params.merge(grant_type: "client_credentials")
      else
        params.merge(grant_type: "password", username: config.username, password: config.password)
      end
    end

    def parse_token_body(body)
      parsed = JSON.parse(body)
      parsed.is_a?(Hash) ? parsed : {}
    rescue JSON::ParserError
      {}
    end

    def warn_insecure(url)
      return if URI(url.to_s).scheme == "https"

      warn "SuiteCRM: token_url does not use HTTPS. The credentials go over the network unencrypted."
    end
  end
end
