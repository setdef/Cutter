# frozen_string_literal: true

require "digest"
require "cutter/build_cop/attempt"
require "cutter/build_cop/ci_run"
require "cutter/build_cop/commit"
require "support/build_cop_clock"

module CIRecords
  # Makes commits and CI runs as GitHub gives them to the build cop.
  MADE = %i[commit ci_run again attempted].freeze
  PAGE = "https://github.com/acme/invoice/actions/runs"

  def self.commit(name, message = "feat: #{name}", parents: 1)
    Cutter::BuildCop::Commit.new(sha: Digest::SHA1.hexdigest(name), message:, parents: Array.new(parents, "0" * 40))
  end

  def self.ci_run(id, commit, conclusion) = attempted(id, commit, Cutter::BuildCop::Attempt.new(1, conclusion))

  def self.again(id, commit, conclusion) = attempted(id, commit, Cutter::BuildCop::Attempt.new(2, conclusion))

  def self.attempted(id, commit, attempt)
    Cutter::BuildCop::CIRun.new(id:, commit: commit.sha, attempt:, created: BuildCopClock::CREATED,
                                url: "#{PAGE}/#{id}")
  end
end
