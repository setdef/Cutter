# frozen_string_literal: true

require "digest"
require "json"
require "support/child_ruby"
require "support/rubygems_stand_in"
require "support/step_environment"

RubyGemsRun = Data.define(:status, :out, :err, :summary, :requests)

class RubyGemsRun
  EXE = File.expand_path("../../exe/rubygems", __dir__)
  ASSET = "/repos/acme/invoice/releases/assets/12"
  RELEASES = JSON.generate({ "" => { "tag" => "v1.2.0", "version" => "1.2.0", "commit" => "4f2a9c1" } })
  # The run's token and the token that asks for the ID token, on standard
  # input; the environment holds others, which the run must not read.
  INPUT = "run-token\nrequest-token"
  SECRETS = %w[run-token request-token id.token rubygems_key].freeze

  def self.run(releases = RELEASES, overrides = {})
    RubyGemsStandIn.open do |stand_in|
      answer(stand_in)
      new(*execute(stand_in.url, { "CUTTER_RELEASES" => releases, **overrides }), stand_in.requests)
    end
  end

  def self.answer(stand_in)
    publish(stand_in)
    stand_in.on("GET /idtoken?api-version=2.0&audience=rubygems.org", { "value" => "id.token" })
    stand_in.on("POST /api/v1/oidc/trusted_publisher/exchange_token", { "rubygems_api_key" => "rubygems_key" }, 201)
    stand_in.says("POST /api/v1/gems", 200, "Successfully registered gem: invoice (1.2.0)")
  end

  def self.publish(stand_in)
    asset = { "name" => "invoice-1.2.0.gem", "url" => "#{stand_in.url}#{ASSET}",
              "digest" => "sha256:#{Digest::SHA256.hexdigest('gem bytes')}" }
    stand_in.on("GET /repos/acme/invoice/releases/tags/v1.2.0", { "assets" => [asset] })
    stand_in.raw("GET #{ASSET}", "gem bytes")
  end

  def self.execute(url, overrides)
    environment = { "GITHUB_API_URL" => url, "ACTIONS_ID_TOKEN_REQUEST_URL" => "#{url}/idtoken?api-version=2.0",
                    "CUTTER_RUBYGEMS_URL" => url,
                    "CUTTER_GITHUB_TOKEN" => "from-environment",
                    "ACTIONS_ID_TOKEN_REQUEST_TOKEN" => "request-from-environment" }
    StepEnvironment.open(environment.merge(overrides)) do |env|
      out, err, status = ChildRuby.capture(env, EXE, stdin_data: INPUT)
      [status.exitstatus, out, err, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end

  def output = out + err + summary

  def asked(line) = requests.find { it.line == line }
end
