# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"

class GitHubErrorCaughtTest < Minitest::Test
  def test_gives_the_error_that_the_rescue_clause_rescued_whatever_its_class
    limit = Cutter::GitHub::Limited.new("GitHub answered 403 to GET /x", status: 403)

    caught = begin
      raise limit
    rescue Cutter::GitHub::Error
      Cutter::GitHub::Error.caught
    end

    assert_same limit, caught
  end

  def test_raises_when_the_rescue_clause_rescued_another_kind_of_error
    error = begin
      raise "not from GitHub"
    rescue RuntimeError
      assert_raises(TypeError) { Cutter::GitHub::Error.caught }
    end

    assert_equal "no Cutter::GitHub::Error is being rescued", error.message
  end

  def test_raises_when_no_rescue_clause_is_being_run
    assert_raises(TypeError) { Cutter::GitHub::Error.caught }
  end
end
