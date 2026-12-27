# frozen_string_literal: true

require "support/bare_trunk"
require "support/carry_answers"
require "support/child_ruby"
require "support/github_stand_in"
require "support/line_server"
require "support/releases_output"
require "support/step_environment"

CarryRun = Data.define(:status, :output, :summary, :message)

class CarryRun
  EXE = File.expand_path("../../exe/carry", __dir__)
  HEAD = "# Changelog\n\n## [Unreleased]\n\n"
  RECORDED = "## [1.0.0] - 2026-11-02\n\n### Added\n\n- Sums.\n"

  # A run of trunk that released 1.1.0, with a fix, after release/1.0 began
  # at 1.0.0. A run gives the same result each time, so it happens once for
  # all the tests that read it.
  RESULT = Hash.new { |results, _| results[nil] = GitHubStandIn.open { carried(it) } }

  def self.result = RESULT[nil]

  module OnTrunk
    def self.place(_trunk, _server, tested)
      # The release stays on trunk's commit.
      tested
    end

    def self.tell(_stand_in) = nil
  end

  def self.carried(stand_in, release = OnTrunk) = BareTrunk.open({}) { Repository.new(stand_in, it, release).run }

  class Repository
    def initialize(stand_in, trunk, release)
      @stand_in = stand_in
      @trunk = trunk
      @server = LineServer.new(trunk)
      @release = release
    end

    def run
      released = @release.place(@trunk, @server, build)
      line = @server.tip("release/1.0")
      CarryAnswers.new(@stand_in, line, released).give
      @release.tell(@stand_in)
      CarryRun.new(*execute(released), @server.message("release/1.0"))
    end

    private

    def build
      line = release("v1.0.0", { "CHANGELOG.md" => "#{HEAD}### Added\n\n- Sums.\n", "lib/total.rb" => "round = :up\n" },
                     "feat: sum")
      @server.cut("release/1.0", line)
      @trunk.push({ "CHANGELOG.md" => "#{HEAD}#{RECORDED}" }, "chore: record v1.0.0 in the changelog")
      release("v1.1.0", { "CHANGELOG.md" => "#{HEAD}### Fixed\n\n- Rounds.\n\n#{RECORDED}",
                          "lib/total.rb" => "round = :even\n" }, "fix: round half to even")
    end

    def release(tag, files, message)
      @trunk.push(files, message)
      @trunk.shas.first.tap { @server.tag(tag, it) }
    end

    def execute(released)
      StepEnvironment.open(variables(released)) do |env|
        out, err, status = ChildRuby.capture(env, EXE, stdin_data: "secret-token\n")
        [status.exitstatus, out + err, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
      end
    end

    def variables(released)
      { "GITHUB_API_URL" => @stand_in.url, "GITHUB_SERVER_URL" => @trunk.server_url, "CUTTER_APP_ID" => "",
        "CUTTER_PUBLISHED" => "true", "CUTTER_RELEASES" => ReleasesOutput.of("v1.1.0", commit: released),
        "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
        "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk" }
    end
  end
end
