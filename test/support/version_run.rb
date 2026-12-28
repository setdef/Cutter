# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/child_ruby"
require "support/step_environment"

# A run for trunk of the version step's script, or the cut step's: its exit
# status, its outputs, the record it wrote, and the requests to GitHub.
VersionRun = Data.define(:status, :outputs, :record, :requests)

class VersionRun
  def self.of(script, stand_in)
    exe = File.expand_path("../../exe/#{script}", __dir__)
    written = Dir.mktmpdir { |folder| execute(exe, stand_in.url, File.join(folder, "version.json")) }
    new(*written, stand_in.requests)
  end

  def self.execute(exe, url, record)
    variables = { "GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "from-environment", "GITHUB_REF_TYPE" => "branch",
                  "GITHUB_REF_NAME" => "trunk", "CUTTER_VERSION_RECORD" => record,
                  "CUTTER_RELEASE_WITHOUT_TAG" => "true" }
    StepEnvironment.open(variables) do |env|
      status = ChildRuby.capture(env, exe, stdin_data: "secret-token").last
      [status.exitstatus, File.read(env.fetch("GITHUB_OUTPUT")), JSON.parse(File.read(record))]
    end
  end

  def tokens = requests.map { it.headers["authorization"] }.uniq
end
