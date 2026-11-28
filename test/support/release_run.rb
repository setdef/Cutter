# frozen_string_literal: true

require "open3"
require "support/canned_release"
require "support/github_stand_in"
require "support/step_environment"

ReleaseRun = Data.define(:status, :out, :err, :requests)

class ReleaseRun
  EXE = File.expand_path("../../exe/release", __dir__)
  # Bundler's variables would hand the child the gems of this project's
  # bundle.
  UNBUNDLED = %w[RUBYOPT RUBYLIB BUNDLE_GEMFILE BUNDLE_BIN_PATH BUNDLER_SETUP GEM_HOME GEM_PATH].to_h { [it, nil] }
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, key| runs[key] = run(*key) }

  def self.of(tag_type, token = "secret-token") = RUNS[[tag_type, token]]

  def self.run(tag_type, token) = against(token) { |canned| canned.release(tag_type) }

  def self.against(token, answers = CannedRelease)
    GitHubStandIn.open do |stand_in|
      yield answers.new(stand_in)
      out, err, status = execute(stand_in.url, token)
      new(status.exitstatus, out, err, stand_in.requests)
    end
  end

  def self.execute(url, token, variables = {})
    # The token goes in on standard input; the one in the environment is a
    # different one, which the run must not read.
    environment = UNBUNDLED.merge("GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "from-environment", **variables)
    StepEnvironment.open(environment) { |env| Open3.capture3(env, Gem.ruby, EXE, stdin_data: token) }
  end

  def output = out + err

  def publishing = requests.drop_while { it.verb == "GET" }.map(&:line)

  def upload(name) = requests.find { it.line.end_with?("?name=#{name}") }.body

  def methods_used = requests.map(&:verb).uniq
end
