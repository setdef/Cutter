# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalAnsweredTest < WinGetTestCase
  def test_writes_a_request_anew_when_a_check_failed_that_may_pass
    github.requested(MAIN, "0.4.0", "Internal-Error-Dynamic-Scan", "Needs-Author-Feedback")

    assert_equal ["Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}", "PATCH #{WinGetAnswers::THERE}/pulls/7"],
                 [propose("0.4.0"), writes.last]
  end

  def test_keeps_the_notes_of_the_version_that_it_writes_anew
    github.requested(MAIN, "0.4.0", "Error-Hash-Mismatch")
    github.pushed(MAIN, "#{WinGetAnswers::FOLDER}/0.4.0/Acme.Invoice.installer.yaml",
                  "ReleaseNotes: Reads CSV.\n#{WinGetAnswers.manifest('0.4.0')}")
    propose("0.4.0")

    assert_match(/\AReleaseNotes: Reads CSV\.\n.*#{WinGetFiles::DIGEST.upcase}\n\z/m, grown.dig("tree", 0, "content"))
  end

  def test_closes_its_request_for_a_version_that_winget_has
    github.published("0.4.0")
    github.requested(MAIN, "0.4.0", "Validation-Merge-Conflict")

    assert_equal ["WinGet has Acme.Invoice 0.4.0.", { "state" => "closed" }],
                 [propose("0.4.0"), stand_in.requests.last.json]
  end

  def test_leaves_a_request_for_a_later_version_open
    github.published("0.4.0")
    github.requested(MAIN, "0.5.0")

    assert_equal ["WinGet has Acme.Invoice 0.4.0.", []], [propose("0.4.0"), writes]
  end
end
