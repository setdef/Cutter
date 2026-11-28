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
  RUNS = Hash.new { |runs, tag_type| runs[tag_type] = run(tag_type) }

  # Returns the run of exe/release for v0.4.0, which points at an object of
  # `tag_type`, while every other job of the run has passed.
  def self.of(tag_type) = RUNS[tag_type]

  def self.run(tag_type)
    GitHubStandIn.open do |stand_in|
      CannedRelease.new(stand_in).release(tag_type)
      out, err, status = execute(stand_in.url)
      new(status.exitstatus, out, err, stand_in.requests)
    end
  end

  def self.execute(url)
    environment = UNBUNDLED.merge("GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "secret-token")
    StepEnvironment.open(environment) { |env| Open3.capture3(env, Gem.ruby, EXE) }
  end

  def output = out + err

  # The requests after the three checks that ask GitHub.
  def publishing = requests.drop(3).map(&:line)

  def methods_used = requests.map(&:verb).uniq
end
