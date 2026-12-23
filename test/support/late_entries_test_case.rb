# frozen_string_literal: true

require "cutter/changelog_file"
require "cutter/history"
require "cutter/late_entries"
require "cutter/project"
require "cutter/project_tags"
require "support/late_trunk"

class LateEntriesTestCase < Minitest::Test
  # v0.4.0's commit lists FIXES under Unreleased, unless a test starts trunk
  # with another changelog.
  FIXES = "`invoice void` keeps the number."
  SENDS = "`invoice send` retries."
  RELEASED = { "0.3.2" => ["`invoice total` rounds to cents."] }.freeze
  RECORDED = { "0.4.0" => [FIXES], **RELEASED }.freeze
  # What git makes of a commit that adds SENDS under Unreleased, once it is
  # rebased over v0.4.0's record commit.
  REBASED = { **RECORDED, "0.4.0" => [FIXES, SENDS] }.freeze

  def initialize(name)
    super
    released([FIXES], RELEASED)
  end

  private

  attr_reader :trunk

  def released(...)
    @trunk = LateTrunk.new
    code(...)
  end

  def recorded = trunk.commit("lib/invoice/version.rb", [], RECORDED)

  def code(...) = trunk.commit("lib/invoice.rb", ...)

  def documentation(...) = trunk.commit("README.md", ...)

  def changelog(github = trunk.github) = Cutter::ChangelogFile.new(github, LateTrunk::PATH, trunk.tip)

  def history(github = trunk.github)
    Cutter::History.new(github, trunk.tip, Cutter::ProjectTags.new(github, Cutter::Project.new(LateTrunk::PATH)))
  end

  def late(github = trunk.github) = Cutter::LateEntries.new(changelog(github), history(github))

  def told_apart = late.then { [it.fresh.map(&:text), it.doubted.map(&:to_s)] }
end
