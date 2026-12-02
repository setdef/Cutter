# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/commit"
require "cutter/build_cop/reverts"

class BuildCopRevertsTest < Minitest::Test
  BROKE = Cutter::BuildCop::Commit.new(sha: "a" * 40, message: "feat: writes CSV", parents: [])
  OTHER = Cutter::BuildCop::Commit.new(sha: "c" * 40, message: "feat: reads TSV", parents: [])
  MESSAGE = "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n".freeze
  REVERT = Cutter::BuildCop::Commit.new(sha: "b" * 40, message: MESSAGE, parents: [])

  class Clone
    attr_reader :asked

    def initialize = @asked = []

    def undoes?(later, commit) = @asked.push([later, commit]).then { true }
  end

  class Failure
    def initialize(clone) = @clone = clone

    attr_reader :clone
  end

  def initialize(name)
    super
    @clone = Clone.new
    @reverts = Cutter::BuildCop::Reverts.new(Failure.new(@clone))
  end

  def test_judges_a_commit_against_the_sha_its_line_holds_once_however_often_it_is_asked
    2.times { @reverts.of?(REVERT, BROKE) }

    assert_equal [[REVERT.sha, BROKE.sha]], @clone.asked
  end

  def test_asks_the_clone_nothing_about_a_commit_whose_line_holds_another_sha
    refute @reverts.of?(REVERT, OTHER)
    assert_empty @clone.asked
  end

  def test_asks_the_clone_about_the_one_sha_of_many_lines_that_it_judges
    message = "#{MESSAGE}This reverts commit #{'e' * 40}.\n"
    many = Cutter::BuildCop::Commit.new(sha: "d" * 40, message:, parents: [])

    assert @reverts.of?(many, BROKE)
    assert_equal [[many.sha, BROKE.sha]], @clone.asked
  end

  def test_asks_the_clone_nothing_for_a_commit_whose_message_holds_no_line
    refute @reverts.of?(BROKE, OTHER)
    assert_empty @clone.asked
  end
end
