# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/winget/check"

class WinGetCheckTest < Minitest::Test
  def test_says_that_winget_is_missing
    check = Cutter::WinGet::Check.new(["cutter-has-no-such-winget"], StringIO.new)

    failure = assert_raises(Cutter::WinGet::Unready) { check.pass({}) }

    assert_equal Cutter::WinGet::Check::ABSENT, failure.message
  end
end
