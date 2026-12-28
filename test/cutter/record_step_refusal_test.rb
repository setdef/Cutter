# frozen_string_literal: true

require "test_helper"
require "support/other_encoding"
require "support/record_step_test_case"

class RecordStepRefusalTest < RecordStepTestCase
  REFUSAL = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"

  def test_stops_when_trunk_has_no_changelog
    @checkout = FakeCheckout.new({ "README.md" => "# Invoice\n" })

    assert_equal [0, "CHANGELOG.md at c0ffee0 on trunk is not a file\n"], [record, summary]
  end

  def test_stops_when_trunks_changelog_has_no_unreleased_heading
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "# Changelog\n" })

    assert_equal [0, "CHANGELOG.md at c0ffee0 on trunk has no ## [Unreleased] heading\n"], [record, summary]
  end

  def test_stops_when_trunks_changelog_is_in_another_encoding_and_pushes_nothing
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "## [Unreleased]\n\n- #{OtherEncoding::CAFE}" })

    assert_equal [0, [], "CHANGELOG.md at c0ffee0 on trunk is not UTF-8; save it as UTF-8\n"],
                 [record, pushed, summary]
  end

  def test_runs_no_record_command_for_a_changelog_in_another_encoding
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "## [Unreleased]\n\n- #{OtherEncoding::CAFE}" })
    record

    assert_empty command.runs
  end

  def test_stops_when_github_refuses_the_push
    @checkout = FakeCheckout.new(TRUNK, answers: [REFUSAL])

    assert_equal [0, "GitHub refused the push to trunk: [remote rejected] (protected branch hook declined)\n"],
                 [record, summary]
  end
end
