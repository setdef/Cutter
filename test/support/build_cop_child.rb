# frozen_string_literal: true

require "support/child_ruby"
require "support/step_environment"

module BuildCopChild
  EXE = File.expand_path("../../exe/build-cop", __dir__)
  # The token goes in on standard input; the one in the environment is a
  # different one, which the run must not read.
  INPUTS = { "CUTTER_CI_WORKFLOW" => "ci.yml", "CUTTER_BRANCHES" => "trunk", "CUTTER_DAYS" => "3",
             "CUTTER_PER_PUSH_WORKFLOW" => "",
             "CUTTER_GITHUB_TOKEN" => "from-environment" }.freeze

  def self.run(api_url, server_url, key)
    environment = INPUTS.merge("GITHUB_API_URL" => api_url, "GITHUB_SERVER_URL" => server_url,
                               "CUTTER_REVERT" => key.fetch(:revert).to_s)
    StepEnvironment.open(environment) do |env|
      out, err, status = ChildRuby.capture(env, EXE, stdin_data: key.fetch(:token))
      [status.exitstatus, out, err, File.read(env.fetch("GITHUB_OUTPUT"))]
    end
  end
end
