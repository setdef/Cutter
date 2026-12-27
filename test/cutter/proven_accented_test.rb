# frozen_string_literal: true

require "test_helper"
require "support/accented_page"
require "support/proven_test_case"

class ProvenAccentedTest < ProvenTestCase
  def test_proves_a_version_between_texts_outside_ascii
    page("0.4.0")

    assert_proven("it writes v0.4.0 into the version files and changes nothing else", "version")
  end

  def test_doubts_a_page_that_changes_beside_such_a_version
    page("0.4.0", "É\n")

    assert_includes ran[1], "it changes #{AccentedPage::PATH}, where"
  end

  private

  def page(version, more = "")
    files = { PARENT => AccentedPage.at("0.3.2"), SHA => AccentedPage.at(version) + more }
    hold(Cutter::CutterCommit.version(["v0.4.0"]).to_s,
         files.transform_values { { settings_file => AccentedPage::SETTINGS, AccentedPage::PATH => it } })
  end
end
