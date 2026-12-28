# frozen_string_literal: true

require "cutter/settings_file"
require "support/fake_proving"
require "support/proven_runs"
require "support/fake_timer"
require "support/step_environment"

class ProvenTestCase < Minitest::Test
  SHA = StepEnvironment::SHA
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  # The commit acme/invoice released 0.3.2 from, tagged v0.3.2.
  TAGGED = "3a1b2c0#{'0' * 33}".freeze
  GEM = "lib/invoice/version.rb"
  URL = ProvenRuns::URL

  def initialize(name)
    super
    @github = FakeProving.new
    @timer = FakeTimer.new(Cutter::ProvingRun::LIMIT)
  end

  private

  attr_reader :github, :timer

  def hold(message, files, **state)
    # The parent's run 5 passed every job, and v0.3.2 is the release
    # before, unless `state` says otherwise.
    scene = { parents: [PARENT], tags: { "v0.3.2" => TAGGED }, listings: [[ProvenRuns.seen(5)]],
              jobs: { 5 => ProvenRuns.green } }.merge(state)
    commits = { SHA => [message, scene.delete(:parents)], **scene.delete(:others).to_h }
    held = files.map { |commit, texts| at(commit, texts) }.reduce({}, :merge)
    @github = FakeProving.new(commits:, files: held,
                              trunk: [TAGGED, PARENT, SHA], **scene)
  end

  def written(before, after, **state)
    # The settings declare version.rb unless `state` gives others.
    settings = state.delete(:settings) { declared }
    hold(Cutter::CutterCommit.version(["v0.4.0"]).to_s,
         { PARENT => { settings_file => settings, GEM => ruby(before) },
           SHA => { settings_file => settings, GEM => ruby(after), **state.delete(:added).to_h } }, **state)
  end

  def at(commit, texts) = texts.transform_keys { [it, commit] }

  def ran(variables = {}) = ProvenRuns.told(@github, @timer, variables)

  def assert_proven(said, kind)
    notice = "4f2a9c1 proves nothing new: #{said}, and every job of its parent's run [5](#{URL}/5) passed.\n"

    assert_equal ["proven=true\nrun-id=5\nkind=#{kind}\n", notice], ran.take(2)
  end

  def assert_doubted(reason)
    assert_equal ["proven=false\nrun-id=\nkind=\n", "4f2a9c1 may prove something new: #{reason}.\n"], ran.take(2)
  end

  def settings_file = Cutter::SettingsFile::PATH

  def declared = "version-files:\n  - {path: #{GEM}, kind: version.rb}\n"

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)
end
