# frozen_string_literal: true

# Raised when a request or the token request fails.
class SuiteCRM::ApiException < StandardError
  def initialize(error = nil)
    super
    set_backtrace(error.backtrace) if error.respond_to?(:backtrace) && error.backtrace
  end
end
