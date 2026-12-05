# frozen_string_literal: true

require "support/bare_trunk"
require "support/child_ruby"
require "support/github_stand_in"
require "support/pin_text"
require "support/step_environment"

PinsRun = Data.define(:status, :output, :readme, :log, :requests)

class PinsRun
  SCRIPT = File.expand_path("../../bin/land-pins", __dir__)
  DISPATCH = "POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches"

  def self.of(readme) = GitHubStandIn.open { |stand_in| on(stand_in, readme) }

  def self.on(stand_in, readme)
    stand_in.on(DISPATCH, {}, 204)
    BareTrunk.open("README.md" => readme) { |trunk| Execution.new(trunk, stand_in).result }
  end

  class Execution
    def initialize(trunk, stand_in)
      @trunk = trunk
      @stand_in = stand_in
    end

    def result
      status, output = execute
      PinsRun.new(status:, output:, readme: @trunk.file("README.md"), log: @trunk.log, requests: requested)
    end

    private

    def requested = @stand_in.requests.map(&:line)

    def execute
      StepEnvironment.open(variables) do |env|
        out, err, status = ChildRuby.capture(env, SCRIPT, stdin_data: "secret-token\n")
        [status.exitstatus, out + err]
      end
    end

    def variables
      { "GITHUB_API_URL" => @stand_in.url, "GITHUB_SERVER_URL" => @trunk.server_url,
        "CUTTER_DEFAULT_BRANCH" => "trunk", "RELEASE_VERSION" => "0.3.0", "RELEASE_COMMIT" => PinText::NEW_COMMIT }
    end
  end
end
