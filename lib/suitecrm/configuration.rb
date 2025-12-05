module SuiteCRM
  class Configuration
    attr_accessor :client_id
    attr_accessor :client_secret
    attr_accessor :api_url
    attr_accessor :token_url
    attr_accessor :version
    attr_accessor :username
    attr_accessor :password

    def initialize
      @client_id = nil
      @client_secret = nil
      @api_url = nil
      @token_url = nil
      @version = "V8"
      @username = nil
      @password = nil
    end
  end
end
