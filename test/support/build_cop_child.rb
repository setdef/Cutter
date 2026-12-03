# frozen_string_literal: true

require "support/app_key"
require "support/child_ruby"
require "support/step_environment"

module BuildCopChild
  EXE = File.expand_path("../../exe/build-cop", __dir__)
  # The token goes in on standard input, and a GitHub App's key after it; the
  # token and the key in the environment are different ones, which the run
  # must not read.
  INPUTS = { "CUTTER_CI_WORKFLOW" => "ci.yml", "CUTTER_BRANCHES" => "trunk", "CUTTER_DAYS" => "3",
             "CUTTER_PER_PUSH_WORKFLOW" => "", "CUTTER_GITHUB_TOKEN" => "from-environment",
             "CUTTER_APP_PRIVATE_KEY" => "key-from-environment" }.freeze
  # The files a run writes: its outputs, its summary, and each command git
  # ran, with its arguments, which git writes to the file GIT_TRACE2 names.
  FILES = %w[GITHUB_OUTPUT GITHUB_STEP_SUMMARY GIT_TRACE2].freeze

  def self.run(api_url, server_url, key)
    StepEnvironment.open(environment(api_url, server_url, key)) do |step|
      env = traced(step)
      out, err, status = ChildRuby.capture(env, EXE, stdin_data: input(key))
      [status.exitstatus, out, err, *FILES.map { File.read(env.fetch(it)) }]
    end
  end

  def self.environment(api_url, server_url, key)
    INPUTS.merge("GITHUB_API_URL" => api_url, "GITHUB_SERVER_URL" => server_url,
                 "CUTTER_REVERT" => key.revert.to_s, "CUTTER_APP_ID" => key.app ? "1234" : "", **key.more)
  end

  def self.traced(env)
    trace = File.join(File.dirname(env.fetch("GITHUB_OUTPUT")), "trace")
    File.write(trace, "")
    env.merge("GIT_TRACE2" => trace)
  end

  def self.input(key)
    # A GitHub App's private key follows the token, on the lines after it.
    token = key.token
    key.app ? "#{token}\n#{AppKey::PEM}" : token
  end
end
