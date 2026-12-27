# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalStoppedTest < WinGetTestCase
  def test_leaves_a_version_that_winget_has
    github.published("0.4.0")

    assert_equal ["WinGet has Acme.Invoice 0.4.0.", []], [propose("0.4.0"), writes]
  end

  def test_leaves_a_version_older_than_the_newest
    github.published("0.5.0")

    assert_equal ["WinGet has or gets a newer version than Acme.Invoice 0.4.0.", []], [propose("0.4.0"), writes]
  end

  def test_stops_when_winget_refuses_the_manifests
    failure = assert_raises(Cutter::WinGet::Unready) do
      propose("0.4.0", check: "puts 'ManifestValidationFail', 'no License'; exit 41")
    end

    assert_equal ["winget validate refused the manifests: ManifestValidationFail no License", []],
                 [failure.message, writes]
  end

  def test_takes_manifests_that_winget_warns_about
    propose("0.4.0", check: "exit 40")

    assert_equal "POST #{WinGetAnswers::THERE}/pulls", writes.last
  end

  def test_stops_without_a_fork
    stand_in.on("GET #{WinGetAnswers::FORK}/git/ref/heads/master", {}, 404)

    failure = assert_raises(Cutter::GitHub::Error) { propose("0.4.0") }

    assert_equal "there is no repository acme-bot/winget-pkgs on GitHub", failure.message
  end
end
