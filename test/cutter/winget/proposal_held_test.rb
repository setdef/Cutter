# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalHeldTest < WinGetTestCase
  def test_says_what_microsoft_waits_for
    github.requested(MAIN, "0.4.0", "Needs-CLA")
    failure = assert_raises(Cutter::WinGet::Unready) { propose("0.4.0") }

    assert_equal ["Microsoft waits for you in #{ADDRESS}, with the label Needs-CLA: " \
                  "#{Cutter::WinGet::Review.hint('Needs-CLA')}", []], [failure.message, writes]
  end
end
