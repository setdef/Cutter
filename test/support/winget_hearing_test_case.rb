# frozen_string_literal: true

require "stringio"
require "cutter/channel_jobs"
require "cutter/github/listed_releases"
require "cutter/step"
require "cutter/winget/community"
require "cutter/winget/releases"
require "cutter/winget_hearing"
require "support/client_test_case"
require "support/microsoft_answers"
require "support/recording_desk"

class WinGetHearingTestCase < ClientTestCase
  ADDRESS = WinGetAnswers::PULL.fetch("html_url")
  HEARING = lambda do |env, connection|
    releases = Cutter::WinGet::Releases.new(Cutter::GitHub::ListedReleases.new(connection, "acme/invoice"))
    jobs = Cutter::ChannelJobs.new(connection, "acme/invoice", "ci.yml", MicrosoftAnswers::NOW)
    Cutter::WinGetHearing.new(env, Cutter::WinGet::Community.new(connection), releases, jobs)
  end
  RED = Struct.new(:busy?).new(true)
  RERUN = "POST #{MicrosoftAnswers::OWN}/actions/jobs/70/rerun".freeze

  def initialize(name)
    super
    @desk = RecordingDesk.new
    @out = StringIO.new
    @microsoft = MicrosoftAnswers.new(stand_in)
  end

  def setup
    super
    @microsoft.settle
    stand_in.on(RERUN)
  end

  private

  attr_reader :desk, :microsoft

  def hear(*turns)
    StepEnvironment.open do |env|
      HEARING.call(env, connection).hear(client, turns).tell(Cutter::Step.new(env, @out), desk)
    end
  end

  def reruns = stand_in.requests.map(&:line).grep(/\APOST /)

  def warned = @out.string

  def assert_cleared(*keys) = assert_equal([[], keys, []], [desk.concerns, desk.cleared, reruns])

  def assert_told(problem) = assert_equal([[], true], [reruns, desk.concerns.first.body("Run 9").include?(problem)])
end
