# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandTagTest < PrepareTestCase
  def test_gives_the_tagged_commit_and_its_version_number
    assert_equal [TIP, "1.0.0", 0], [*given("v1.0.0"), checkout.fetches]
  end

  def test_gives_no_version_number_for_a_tag_that_is_none
    assert_equal [TIP, ""], given("nightly")
  end

  private

  def given(tag)
    prepare("GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => tag, "GITHUB_SHA" => TIP)
    outputs.values_at("commit", "version")
  end
end
