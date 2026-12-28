# frozen_string_literal: true

require "test_helper"
require "support/line_release_test_case"

class ReleaseCommandCopyTest < LineReleaseTestCase
  NOT_UTF_8 = [255].pack("C").force_encoding("UTF-8").freeze
  REFUSED = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"

  def test_files_an_issue_for_a_section_that_trunk_cant_take
    { nil => "CHANGELOG.md at c0ffee0 on trunk is not a file", NOT_UTF_8 => "is not UTF-8; save it as UTF-8",
      "# Changelog\n" => "has no ## [Unreleased] heading" }.each do |changelog, why|
      copy(FakeCheckout.new({ "CHANGELOG.md" => changelog }.compact))

      assert_left(why)
    end
  end

  def test_files_an_issue_for_a_section_that_it_cant_push
    { [REFUSED] => "GitHub refused the push to trunk", [""] => "git push failed",
      [FakeCheckout::LOST] * 3 => "trunk moved under every try to record v1.0.1" }.each do |answers, why|
      copy(FakeCheckout.new({ "CHANGELOG.md" => InvoiceChangelog::TAGGED }, answers:))

      assert_left(why)
    end
  end

  private

  def assert_left(why)
    assert_equal [0, ["v1.0.1"], ["Cutter can't finish the release of `v1.0.1`"]],
                 [ran.status, github.published.map(&:tag), tracker.changes.map(&:title)]
    assert_includes summary, why
  end
end
