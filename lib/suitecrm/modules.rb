# frozen_string_literal: true

# Lists the records of a module. The same as SuiteCRM::Module.list.
class SuiteCRM::Modules
  class << self
    def get(name, params = {})
      SuiteCRM::Module.list(name, params)
    end
  end
end
