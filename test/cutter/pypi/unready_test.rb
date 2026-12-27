# frozen_string_literal: true

require "test_helper"
require "cutter/pypi/unready"

class PyPIUnreadyTest < Minitest::Test
  def test_gives_its_text_as_the_problem_of_every_release
    assert_equal ["no uv"], Cutter::PyPI::Unready.new("no uv").problems([], "0.4.0")
  end
end
