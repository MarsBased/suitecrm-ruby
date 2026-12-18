# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Ruby gem (`suitecrm-ruby`) that wraps the SuiteCRM V8 JSON:API. The gem has no Rails dependency. The repository has no `bin/dockerdev` and no Docker services.

## Commands

The project follows the MarsBased meta-tools guide: mise for Ruby, env, and tasks, and lefthook for Git hooks. Ruby comes from `.ruby-version`. `mise.toml` loads `.env`.

```bash
mise install                               # Ruby and lefthook
mise run setup                             # .env, bundle install, lefthook install. Safe to rerun
mise run test                              # all specs
mise run test spec/module_spec.rb:25       # one example
mise run lint                              # RuboCop (lint:fix autocorrects)
mise run ci                                # bundle exec rake: RuboCop, then RSpec
mise run console                           # bin/console
```

- CI (`.github/workflows/ci.yml`) runs `bundle exec rake` without mise. The `Rakefile` default task runs `rubocop` and `spec`. The workflow repeats the `.env.example` values as `env`.
- The lefthook pre-commit hook runs RuboCop with autocorrect on staged files. The pre-push hook runs the specs.
- `.rubocop_todo.yml` holds the old offenses. Remove entries from it when you fix code. Do not add new entries.

## Architecture

- `lib/suitecrm-ruby.rb` is the entry point. It loads all files and exposes `SuiteCRM.configure`, `SuiteCRM.configuration`, and `SuiteCRM.reset`.
- `SuiteCRM::Connection` (`lib/suitecrm/connection.rb`) is the only HTTP layer. It uses Faraday and has class-level `get`, `post`, `patch`, and `delete`. Each call returns the parsed JSON body as a Hash.
- `Module`, `Modules`, `Relationship`, and `Meta` are thin class-method wrappers. Each method only builds a V8 endpoint path and calls `Connection`. Callers pass JSON:API payloads (`{ data: { type:, id:, attributes: } }`) as plain hashes.
- Any Faraday error becomes `SuiteCRM::ApiException`. HTTP error status codes do not raise; the caller gets the parsed error body.

### Authentication and state

- `Connection` gets an OAuth2 token from `token_url` with the `password` grant. It sends `client_id`, `client_secret`, `username`, and `password`.
- `Connection` stores the token and the configuration values in class-level instance variables on the first request. A later change to `SuiteCRM.configuration` has no effect on `Connection` until the token is `nil` again. `SuiteCRM.reset` does not clear this state.
- Before each request, `Connection` decodes the JWT without verification. It gets a new token 60 seconds before `exp`.
- `GET` requests also send the params as a JSON body, not as a query string.

## Tests

- Specs use RSpec with VCR and WebMock. Cassettes are in `fixtures/vcr_cassettes/`.
- Each example uses `record: :none`. Thus specs replay cassettes only and make no real HTTP calls. A new example needs a new cassette, which you must record against a real SuiteCRM instance.
- Specs read `API_URL`, `TOKEN_URL`, `CLIENT_ID`, and `CLIENT_SECRET` from `.env`. VCR matches on the method and URI, so the URLs in `.env.example` must match the cassettes.
- The cassette tokens are expired. `spec_helper.rb` makes VCR ignore `TOKEN_URL` and stubs it with WebMock, which returns a token valid for one hour. Thus a new cassette needs no token request.

## Known issues

- `Module.list` and `Modules.get` call the same endpoint.
