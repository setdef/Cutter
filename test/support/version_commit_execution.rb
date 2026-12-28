# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/bare_trunk"
require "support/canned_untagged"
require "support/child_ruby"
require "support/github_stand_in"
require "support/release_run"
require "support/untagged_execution"
require "support/untagged_record"

module VersionCommitExecution
  # A run of exe/release for a push to trunk whose changelog calls for
  # v0.4.0, while the gem's declared version file, on trunk's tip as at the
  # run's commit, states 0.3.2.
  TOKEN = "secret-token"
  GEM = "lib/invoice/version.rb"
  SETTINGS = "version-files:\n  - {path: #{GEM}, kind: version.rb}\n".freeze
  OLD = %(module Invoice\n  VERSION = "0.3.2"\nend\n)
  Result = Data.define(:status, :out, :file, :log, :requests)

  def self.run = @run ||= GitHubStandIn.open { |stand_in| executed(stand_in) }

  def self.executed(stand_in)
    answer(stand_in)
    BareTrunk.open(GEM => OLD) { |trunk| Dir.mktmpdir { pushed(stand_in, trunk, File.join(it, "version.json")) } }
  end

  def self.answer(stand_in)
    CannedUntagged.new(stand_in).answer(UntaggedExecution::SAME)
    contents = "GET #{CannedRelease::REPO}/contents"
    stand_in.raw("#{contents}/.config/cutter.yml?ref=#{StepEnvironment::SHA}", SETTINGS)
    stand_in.raw("#{contents}/#{GEM}?ref=#{StepEnvironment::SHA}", OLD)
    stand_in.on("POST #{CannedRelease::REPO}/actions/workflows/ci.yml/dispatches", {}, 204)
  end

  def self.pushed(stand_in, trunk, record)
    File.write(record, JSON.generate(UntaggedRecord::RECORD))
    variables = UntaggedRecord.variables(stand_in.url, record).merge("GITHUB_SERVER_URL" => trunk.server_url)
    status, out = execute(variables)
    Result.new(status, out, trunk.file(GEM), trunk.log, stand_in.requests)
  end

  def self.execute(variables)
    StepEnvironment.open(variables) do |env|
      out, err, status = ChildRuby.capture(env, ReleaseRun::EXE, stdin_data: "#{TOKEN}\n")
      [status.exitstatus, out + err]
    end
  end
end
