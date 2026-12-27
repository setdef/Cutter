# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalOpenTest < WinGetTestCase
  def test_leaves_the_request_that_adds_the_version
    github.requested(MAIN, "0.4.0")

    assert_equal ["Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}", []], [propose("0.4.0"), writes]
  end

  def test_puts_the_next_version_into_the_open_request
    github.published("0.3.0")
    github.requested(MAIN, "0.4.0")
    propose("0.5.0")

    assert_equal ["PATCH #{WinGetAnswers::FORK}/git/refs/heads/#{MAIN}", "PATCH #{WinGetAnswers::THERE}/pulls/7"],
                 writes.last(2)
  end

  def test_keeps_the_words_that_reviewers_read
    github.requested(MAIN, "0.4.0")
    propose("0.5.0")

    assert_match(/\AMoniker: reviewed\nPackageVersion: 0\.5\.0$/,
                 grown.dig("tree", 0, "content"))
  end

  def test_opens_a_request_apart_for_a_patch_of_an_older_line
    github.unrequested("#{MAIN}-1.0.1")
    github.requested(MAIN, "1.1.0")
    propose("1.0.1")

    assert_equal "acme-bot:#{MAIN}-1.0.1", asked.fetch("head")
  end

  def test_leaves_an_older_patch_of_the_newest_line
    github.requested(MAIN, "1.0.2")
    propose("1.0.1")

    assert_empty writes
  end
end
