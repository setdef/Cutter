# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepIssueTest < PyPITestCase
  def test_files_one_issue_that_gives_the_whole_way_out
    pypi_with(said: { "token" => "PyPI answered 422" })
    publish
    body = desk.concerns.fetch(0).body("[Run 7](https://example.com)")

    ["cutter connect pypi\n", "run the `pypi` job of the run named below again", "14 days"].each do |said|
      assert_includes body, said
    end
  end

  def test_says_which_input_to_give_when_it_cant_read_the_releases
    concern = Cutter::UnpublishedWheels.unread.concern("the releases input is no object")

    assert_equal "Cutter can't tell which releases to publish to PyPI", concern.title
  end
end
