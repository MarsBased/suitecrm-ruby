# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Ruby gem (`suitecrm-ruby`) that wraps the SuiteCRM V8 JSON:API. Its consumer is the naiz Rails app, whose Gemfile tracks this repository. The gem has no Rails dependency. The repository has no `bin/dockerdev` and no Docker services.

## Commands

The project follows the MarsBased meta-tools guide: mise for Ruby, env, and tasks, and lefthook for Git hooks. Ruby comes from `.ruby-version`. `mise.toml` loads `.env`.

Use the mise tasks. Do not call `bundle exec rspec` or `rubocop` directly.

```bash
mise install                               # Ruby and lefthook
mise run setup                             # .env, bundle install, lefthook install. Safe to rerun
mise run test                              # all specs
mise run test spec/module_spec.rb:25       # one example
mise run lint                              # RuboCop (lint:fix autocorrects)
mise run ci                                # bundle exec rake: RuboCop, then RSpec
mise run console                           # bin/console
```

- CI (`.github/workflows/ci.yml`) runs on each push without mise. It loads `.env.example` into the environment, runs `bundle exec rake`, and checks that the built gem holds only `lib/` and `README.md`. Then it installs the built gem and loads it outside the repository.
- The lefthook pre-commit hook runs RuboCop with autocorrect on staged files. The pre-push hook runs the specs.
- `.rubocop_todo.yml` holds the offenses of the old spec files only. Remove entries from it when you fix code. Do not add new entries.

## Architecture

- `lib/suitecrm-ruby.rb` is the entry point. It requires `suitecrm/version` first, because the other files use the compact `class SuiteCRM::X` form and need the `SuiteCRM` module to exist.
- `SuiteCRM::Connection` (`lib/suitecrm/connection.rb`) is the only HTTP layer. It has class-level `get`, `post`, `patch`, and `delete`. Each call returns the parsed JSON body as a Hash.
- `Module`, `Modules`, `Relationship`, and `Meta` are thin class-method wrappers. Each method only builds a V8 endpoint path and calls `Connection`. Callers pass JSON:API payloads (`{ data: { type:, id:, attributes: } }`) as plain hashes. `Modules.get` calls `Module.list`.
- Any error in a request, including a body that is not JSON, becomes `SuiteCRM::ApiException`. HTTP error status codes with a JSON body do not raise; the caller gets the parsed error body.
- `GET` requests send the params as a query string (`filter[name][eq]=x`, `page[size]=20`), as the SuiteCRM V8 endpoint docs show. The SuiteCRM `ParamsMiddleware` merges the query and the parsed body, so the earlier JSON body on GET also worked.

### Authentication and state

- `Connection` gets an OAuth2 token from `token_url`. It uses the `password` grant when `username` is set, otherwise `client_credentials`.
- A failed token request raises `SuiteCRM::ApiException` with the HTTP status and the OAuth error.
- `Connection` reads `SuiteCRM.configuration` on each request. It keeps only the token, behind a mutex. `SuiteCRM.reset` clears the configuration and calls `Connection.reset!`.
- Before each request, `Connection` decodes the JWT without verification. It gets a new token 60 seconds before `exp`.
- `Connection` warns on stderr when `token_url` does not use HTTPS.

## Tests

- Specs use RSpec with VCR and WebMock. Cassettes are in `fixtures/vcr_cassettes/`.
- `spec_helper.rb` resets and configures the gem from `.env` before each example, and stubs `TOKEN_URL` with a token valid for one hour. VCR ignores `TOKEN_URL`, so cassettes never contain credentials.
- The cassette examples use `record: :none`, so they make no real HTTP calls. A new cassette needs a real SuiteCRM instance. VCR replaces the `Authorization` header with `<AUTHORIZATION>`. Check new cassettes for personal data before you commit them.
- VCR matches on the method and URI, so `API_URL` in `.env.example` must match the cassettes.
- `connection_spec.rb` and `module_list_spec.rb` use WebMock stubs only, with no cassette.
