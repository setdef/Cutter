# frozen_string_literal: true

require "test_helper"
require "support/canned_files"
require "support/child_ruby"
require "support/github_stand_in"
require "support/step_environment"

class ProvenExecutableTest < Minitest::Test
  EXE = File.expand_path("../../exe/proven", __dir__)
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  REPO = "/repos/acme/invoice"
  Ran = Data.define(:status, :outputs, :requests)

  def self.ran
    GitHubStandIn.open do |stand_in|
      answer(stand_in)
      Ran.new(*execute(stand_in.url), stand_in.requests)
    end
  end

  def self.execute(url)
    StepEnvironment.open("GITHUB_API_URL" => url) do |env|
      [ChildRuby.capture(env, EXE, stdin_data: "secret-token").last.exitstatus, File.read(env.fetch("GITHUB_OUTPUT"))]
    end
  end

  def self.answer(stand_in)
    sha = StepEnvironment::SHA
    stand_in.on("GET #{REPO}/git/commits/#{sha}", { message: "chore: write v0.4.0 into the version files",
                                                    parents: [{ sha: PARENT }] })
    settings = "version-files:\n  - {path: lib/invoice/version.rb, kind: version.rb}\n"
    CannedFiles.new(stand_in, REPO).hold([".config/cutter.yml", PARENT] => settings,
                                         [".config/cutter.yml", sha] => settings,
                                         ["lib/invoice/version.rb", PARENT] => ruby("0.3.2"),
                                         ["lib/invoice/version.rb", sha] => ruby("0.4.0"))
    passed(stand_in)
  end

  def self.passed(stand_in)
    stand_in.on("GET #{REPO}/actions/workflows/ci.yml/runs?head_sha=#{PARENT}&per_page=100",
                { workflow_runs: [{ id: 5, event: "push", status: "completed",
                                    html_url: "https://github.com/acme/invoice/actions/runs/5" }] })
    stand_in.on("GET #{REPO}/actions/runs/5/jobs?filter=latest&per_page=30",
                { total_count: 1, jobs: [{ id: 1, name: "test", conclusion: "success", steps: [] }] })
  end

  def self.ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)

  # One run serves every test, since it gives the same result each time.
  RUN = ran

  def test_says_a_version_commit_proves_nothing_new_and_succeeds
    assert_equal [0, "proven=true\nrun-id=5\nkind=version\n"], [RUN.status, RUN.outputs]
  end

  def test_reads_the_token_from_standard_input_alone
    assert_equal ["Bearer secret-token"], RUN.requests.map { it.headers["authorization"] }.uniq
  end
end
