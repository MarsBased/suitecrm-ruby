# frozen_string_literal: true

require_relative "lib/suitecrm/version"

Gem::Specification.new do |spec|
  spec.name = "suitecrm-ruby"
  spec.version = SuiteCRM::VERSION
  spec.authors = ["Dino Simone"]
  spec.email = ["dino@simone.is"]

  spec.summary = "Ruby client for SuiteCRM's V8 API"
  spec.description = "Implements basic functionality needed to create and find records in SuiteCRM."
  spec.homepage = "https://github.com/dinosimone/suitecrm-ruby"
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.14")

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/dinosimone/suitecrm-ruby"
  spec.metadata["rubygems_mfa_required"] = "true"
  # spec.metadata["changelog_uri"] = "TODO: Put your gem"s CHANGELOG.md URL here."

  # Only the library. The fixtures hold recorded API data and must not ship.
  spec.files = Dir["lib/**/*.rb", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "jwt", "~> 2.10"

  spec.add_development_dependency "rake", "~> 13.0", ">= 13.0.6"
  spec.add_development_dependency "rspec", "~> 3.10"
  spec.add_development_dependency "rubocop", "~> 1.86"
  spec.add_development_dependency "rubocop-rspec", "~> 3.9"
  spec.add_development_dependency "vcr", "~> 6.0"
  spec.add_development_dependency "webmock", "~> 3.13"
end
