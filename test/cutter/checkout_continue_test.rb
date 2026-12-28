# frozen_string_literal: true

require "test_helper"
require "support/trunk_checkout_test_case"

class CheckoutContinueTest < TrunkCheckoutTestCase
  VERSION = "chore: write v0.4.0 into the version files"
  RECORD = "chore: record v0.4.0 in the changelog"
  FILES_THEN = { "VERSION" => "0.4.0\n", "CHANGELOG.md" => "Recorded.\n" }.freeze

  def setup
    super
    trunk.push_to("refs/tags/v0.4.0", { "VERSION" => "0.4.0\n" }, VERSION)
  end

  def test_brings_the_released_commit_to_the_branch_with_the_next_one
    push_record

    assert_equal [RECORD, VERSION], subjects.take(2)
  end

  def test_makes_the_next_commit_on_the_tip_when_the_branch_has_gone_on
    trunk.push({ "README.md" => "# Invoices\n" }, "docs: name the project")
    push_record

    assert_equal [RECORD, "docs: name the project"], subjects.take(2)
  end

  def test_keeps_the_files_of_the_checkout
    push_record

    assert_equal(FILES_THEN, FILES_THEN.to_h { |path, _| [path, trunk.file(path)] })
  end

  private

  def push_record
    push(FILES_THEN, RECORD) { it.continue_from(tagged("v0.4.0")) }
  end
end
