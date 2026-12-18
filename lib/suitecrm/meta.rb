# frozen_string_literal: true

# Reads the metadata of the SuiteCRM instance.
class SuiteCRM::Meta
  class << self
    def get
      SuiteCRM::Connection.get "meta/modules", {}
    end
  end
end
