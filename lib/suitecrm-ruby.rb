# frozen_string_literal: true

require "suitecrm/version"
require "suitecrm/configuration"
require "suitecrm/api_exception"
require "suitecrm/connection"
require "suitecrm/modules"
require "suitecrm/module"
require "suitecrm/relationship"
require "suitecrm/meta"

# Ruby client for the SuiteCRM V8 API.
module SuiteCRM
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def reset
      @configuration = Configuration.new
      Connection.reset!
    end

    def configure
      yield(configuration)
    end
  end
end
