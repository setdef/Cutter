# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalWordsTest < WinGetTestCase
  PATH = "#{WinGetAnswers::FOLDER}/0.4.0/Acme.Invoice.installer.yaml".freeze
  CLOSED = { **WinGetAnswers::PULL, "state" => "closed" }.freeze

  def setup
    super
    github.published("0.3.0")
    github.requested(MAIN, "0.4.0")
  end

  def test_keeps_the_words_of_a_request_that_microsoft_closed
    github.asked(MAIN, CLOSED)
    propose("0.5.0")

    assert_match(/\AMoniker: reviewed$/, written)
  end

  def test_takes_the_words_that_winget_has_once_microsoft_merged_the_request
    github.asked(MAIN, { **CLOSED, "merged_at" => "2026-12-26T10:00:00Z" })
    propose("0.5.0")

    refute_includes written, "Moniker"
  end

  def test_takes_the_words_that_winget_has_when_the_branch_is_gone
    github.asked(MAIN, CLOSED)
    github.pushed(MAIN, PATH, "")
    propose("0.5.0")

    refute_includes written, "Moniker"
  end

  private

  def written = grown.dig("tree", 0, "content")
end
