# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/step"
require "cutter/told_releases"
require "cutter/unpublished_wheels"
require "support/recording_desk"

class ToldReleasesTest < Minitest::Test
  def initialize(name)
    super
    @desk = RecordingDesk.new
    @out = StringIO.new
  end

  def test_files_an_issue_for_an_input_it_cant_read_and_succeeds
    assert_equal(0, told.read { raise Cutter::UnknownRelease, "unread" })
    assert_equal [["Cutter can't tell which releases to publish to PyPI"], "::warning::unread\n"],
                 [@desk.concerns.map(&:title), @out.string]
  end

  private

  def told = Cutter::ToldReleases.new(@desk, Cutter::Step.new({}, @out), Cutter::UnpublishedWheels)
end
