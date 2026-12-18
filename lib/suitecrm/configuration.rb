# frozen_string_literal: true

# Settings for SuiteCRM.configure.
class SuiteCRM::Configuration
  attr_accessor :client_id, :client_secret, :api_url, :token_url, :version, :username, :password

  def initialize
    @client_id = nil
    @client_secret = nil
    @api_url = nil
    @token_url = nil
    @version = "V8"
    @username = nil
    @password = nil
  end

  # Hides the secrets in logs and consoles.
  def inspect
    "#<#{self.class} api_url=#{api_url.inspect} token_url=#{token_url.inspect} " \
      "client_id=#{client_id.inspect} username=#{username.inspect} client_secret=[FILTERED] password=[FILTERED]>"
  end
end
