# frozen_string_literal: true

require "test_helper"
require "support/beside_record_test_case"

class RecordStepBesideTest < BesideRecordTestCase
  def test_writes_the_version_and_the_record_in_one_commit
    record_with

    assert_equal([["chore: record v0.4.0 in the changelog", %(VERSION = "0.4.0"\n), BROUGHT]],
                 pushed.map { [it.message, *it.files.values_at(GEM, "docs/later.md")] })
    assert_includes pushed_file("CHANGELOG.md"), "## [0.4.0] - 2026-11-27\n"
  end

  def test_makes_the_commit_on_the_released_one_where_the_branch_has_not_gone_on
    record_with

    assert_equal [InvoiceRepository::TAGGED], checkout.continued
  end

  def test_writes_the_version_into_the_files_it_finds
    @settings = "title: Invoice\n"
    record_with

    assert_equal %(VERSION = "0.4.0"\n), pushed_file(GEM)
  end

  def test_leaves_the_files_of_a_branch_that_holds_the_released_commit
    @checkout = FakeCheckout.new(FILES)
    record

    assert_equal [%(VERSION = "0.3.2"\n), []], [pushed_file(GEM), checkout.continued]
  end
end
