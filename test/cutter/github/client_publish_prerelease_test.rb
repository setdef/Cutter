# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientPublishPrereleaseTest < ClientTestCase
  BETA = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)

  def test_creates_the_draft_of_a_prerelease_page_as_a_prerelease
    publish_no_files(Cutter::Page.new("Invoice 2.0.0-beta.1", "", Cutter::Tag.new("v2.0.0-beta.1", "", BETA)),
                     "v2.0.0-beta.1")

    assert_equal [true, true], request(0).json.values_at("draft", "prerelease")
  end
end
