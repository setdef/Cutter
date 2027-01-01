# frozen_string_literal: true

require "stringio"
require "time"
require "cutter/channel_jobs"
require "cutter/github/listed_releases"
require "cutter/listed_gems"
require "cutter/waiting_gems"
require "support/client_test_case"
require "support/gem_release_answers"
require "support/step_environment"

class WaitingGemsTestCase < ClientTestCase
  QUIET = Struct.new(:busy?).new(false)
  BUSY = Struct.new(:busy?).new(true)

  def initialize(name)
    super
    @github = GemReleaseAnswers.new(stand_in)
    @out = StringIO.new
    @summary = +""
  end

  private

  attr_reader :github, :summary

  def look(turn = QUIET)
    StepEnvironment.open do |env|
      waiting.publish(cop, [turn], Cutter::Step.new(env, @out))
      @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
    end
  end

  def waiting
    listed = Cutter::GitHub::ListedReleases.new(connection, "acme/invoice")
    jobs = Cutter::ChannelJobs.new(connection, "acme/invoice", "ci.yml", GemReleaseAnswers::NOW)
    Cutter::WaitingGems.new(Cutter::ListedGems.new(listed), jobs)
  end

  def asked = stand_in.requests.map(&:line)

  def reruns = asked.grep(/\APOST /)

  def warned = @out.string
end
