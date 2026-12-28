# frozen_string_literal: true

require "test_helper"
require "support/accented_page"
require "support/cut_test_case"

class CutAccentedTest < CutTestCase
  FILES = CutTestCase::FILES.merge(".config/cutter.yml" => AccentedPage::SETTINGS,
                                   AccentedPage::PATH => AccentedPage.at("0.3.2")).freeze

  def test_releases_a_cut_commit_with_the_version_between_texts_outside_ascii
    writes(AccentedPage::PATH => AccentedPage.at("0.4.0"))
    run_cut

    assert_equal([["v0.4.0", CUT]], github.created.map { [it.tag, it.commit] })
  end

  def test_releases_nothing_from_a_cut_commit_that_leaves_such_a_page_out
    writes({})

    assert_parted("it leaves #{AccentedPage::PATH} at a lower version")
  end
end
