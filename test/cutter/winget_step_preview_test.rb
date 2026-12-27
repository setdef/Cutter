# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepPreviewTest < WinGetStepTestCase
  def test_shows_the_manifests_of_the_newest_release_and_needs_no_token
    list("v0.3.0", "v2.0.0-beta.1", "v0.4.0")
    ran = run_step({}, token: "")

    assert_equal [0, [], nil], [ran.status, writes, ran.concerns]
    assert_match(/\ACutter would propose Acme\.Invoice 0\.4\.0 to Micro.*^Acme\.Invoice\.installer\.yaml:$/m,
                 ran.summary)
  end

  def test_says_that_winget_has_the_newest_release
    list("v0.4.0")
    github.published("0.4.0")

    assert_equal "WinGet has Acme.Invoice 0.4.0.\n", run_step({}).summary
  end

  def test_says_that_there_is_nothing_to_propose
    listed(WinGetStepRun::LISTED.call("v0.4.0").merge("published_at" => nil))

    assert_equal "#{Cutter::WinGet::Preview::NONE}\n", run_step({}).summary
  end

  def test_says_why_it_cant_tell
    list("v0.4.0")
    released("v0.4.0", "invoice-0.4.0.gem")
    ran = run_step({})

    assert_equal [0, "Cutter can't tell what it would propose to WinGet: the release " \
                     "#{Cutter::WinGet::Installers::NONE}\n"], [ran.status, ran.summary]
  end

  private

  def list(*tags) = listed(*tags.map(&WinGetStepRun::LISTED))

  def listed(*releases) = stand_in.on("GET /repos/acme/invoice/releases?per_page=100", releases)
end
