# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepRewordedTest < RecordStepTestCase
  # v0.4.0's fix, reworded after its tagged commit, with a fix written right
  # after it, which may be new.
  REWORDED = InvoiceChangelog::TAGGED.sub(
    "- `invoice void` no longer fails on an invoice with no lines.\n",
    "- `invoice void` no longer fails on an invoice without lines.\n- `invoice void` keeps the invoice's number.\n"
  )
  DOUBT = "Cutter can't tell whether \"`invoice void` no longer fails on an invoice without lines.\" and " \
          "\"`invoice void` keeps the invoice's number.\" in CHANGELOG.md at c0ffee0 on trunk are new entries or " \
          "some of v0.4.0's reworded or moved, so it took them out of ## [Unreleased] with v0.4.0's entries; " \
          "add again any of them that is new"

  def initialize(name)
    super
    @checkout = FakeCheckout.new(TRUNK.merge("CHANGELOG.md" => REWORDED))
  end

  def test_takes_the_entries_out_of_unreleased_with_the_releases
    record

    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.0\]/, pushed_file("CHANGELOG.md"))
  end

  def test_warns_of_the_entries_it_takes_out_though_they_may_be_new
    record

    assert_equal(["#{DOUBT}.", "::warning::#{DOUBT}"], [summary, out.string].map { it.lines(chomp: true).first })
  end
end
