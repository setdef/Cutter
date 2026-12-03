# frozen_string_literal: true

require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/log_lines"
require "support/step_environment"

ReleaseRun = Data.define(:status, :out, :err, :requests)

class ReleaseRun
  EXE = File.expand_path("../../exe/release", __dir__)
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, key| runs[key] = run(*key) }

  def self.of(tag_type, token = "secret-token") = RUNS[[tag_type, token]]

  def self.run(tag_type, token) = against(token) { |canned| canned.release(tag_type) }

  def self.against(token, answers = CannedRelease, variables = {})
    GitHubStandIn.open do |stand_in|
      yield answers.new(stand_in)
      out, err, status = execute(stand_in.url, token, variables)
      new(status.exitstatus, out, err, stand_in.requests)
    end
  end

  def self.execute(url, token, variables = {})
    # The token goes in on standard input; the one in the environment is a
    # different one, which the run must not read.
    environment = { "GITHUB_API_URL" => url, "GITHUB_SERVER_URL" => "https://github.com",
                    "CUTTER_GITHUB_TOKEN" => "from-environment", "CUTTER_APP_ID" => "", **variables }
    StepEnvironment.open(environment) { |env| ChildRuby.capture(env, EXE, stdin_data: token) }
  end

  def output = out + err

  def publishing = requests.drop_while { it.verb == "GET" }.map(&:line)

  def upload(name) = requests.find { it.line.end_with?("?name=#{name}") }.body

  def methods_used = requests.map(&:verb).uniq
end
