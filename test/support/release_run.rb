# frozen_string_literal: true

require "open3"
require "support/canned_release"
require "support/github_stand_in"
require "support/step_environment"

ReleaseRun = Data.define(:status, :out, :err, :requests)

# One run of exe/release as release.yml runs it: in a Ruby of its own, with
# no gems but the standard library's, against a GitHubStandIn. It holds the
# exit status, what the run wrote, and the requests the stand-in received.
class ReleaseRun
  EXE = File.expand_path("../../exe/release", __dir__)
  # Bundler's variables would hand the child the gems of this project's
  # bundle.
  UNBUNDLED = %w[RUBYOPT RUBYLIB BUNDLE_GEMFILE BUNDLE_BIN_PATH BUNDLER_SETUP GEM_HOME GEM_PATH].to_h { [it, nil] }
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, key| runs[key] = run(*key) }

  # Returns the run of exe/release for v0.4.0, which points at an object of
  # `tag_type`, while every other job of the run has passed. The run reads
  # `token` from its standard input, and finds a different one in its
  # environment, which it must not read.
  def self.of(tag_type, token = "secret-token") = RUNS[[tag_type, token]]

  def self.run(tag_type, token) = against(token) { |canned| canned.release(tag_type) }

  # Runs against a stand-in that answers as the block tells an `answers`,
  # a CannedRelease or a class of it.
  def self.against(token, answers = CannedRelease)
    GitHubStandIn.open do |stand_in|
      yield answers.new(stand_in)
      out, err, status = execute(stand_in.url, token)
      new(status.exitstatus, out, err, stand_in.requests)
    end
  end

  def self.execute(url, token, variables = {})
    environment = UNBUNDLED.merge("GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "from-environment", **variables)
    StepEnvironment.open(environment) { |env| Open3.capture3(env, Gem.ruby, EXE, stdin_data: token) }
  end

  def output = out + err

  # The requests after the checks, which only ask.
  def publishing = requests.drop_while { it.verb == "GET" }.map(&:line)

  # The body of the upload of the file named `name`.
  def upload(name) = requests.find { it.line.end_with?("?name=#{name}") }.body

  def methods_used = requests.map(&:verb).uniq
end
