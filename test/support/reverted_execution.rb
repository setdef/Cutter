# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/bare_trunk"
require "support/canned_untagged"
require "support/child_ruby"
require "support/github_stand_in"
require "support/release_run"
require "support/reverted_pair"
require "support/untagged_execution"
require "support/untagged_record"

module RevertedExecution
  # A run of exe/release for a push to trunk whose changelog calls for
  # v0.4.0, while a commit that it contains is reverted on trunk, in a
  # repository that git reads.
  Result = Data.define(:status, :out, :requests)

  def self.run = @run ||= GitHubStandIn.open { with_trunk(it) }

  def self.with_trunk(stand_in) = BareTrunk.open("a.rb" => "1\n") { against(stand_in, it) }

  def self.against(stand_in, trunk)
    reverted = RevertedPair.on(trunk)
    answer(stand_in, reverted)
    status, out = Dir.mktmpdir { execute(stand_in.url, trunk.server_url, File.join(it, "version.json")) }
    Result.new(status, out.gsub(reverted.bad[0, 7], "BAD"), stand_in.requests)
  end

  def self.answer(stand_in, reverted)
    canned = CannedUntagged.new(stand_in)
    canned.answer(UntaggedExecution::SAME)
    canned.tip(reverted.revert)
    reverted.answers.each { |path, body| stand_in.on("GET #{CannedRelease::REPO}/#{path}", body) }
  end

  def self.execute(url, server, record)
    File.write(record, JSON.generate(UntaggedRecord::RECORD))
    StepEnvironment.open(UntaggedRecord.variables(url, record).merge("GITHUB_SERVER_URL" => server)) do |env|
      out, err, status = ChildRuby.capture(env, ReleaseRun::EXE, stdin_data: "secret-token\n")
      [status.exitstatus, out + err]
    end
  end
end
