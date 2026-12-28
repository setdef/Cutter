# frozen_string_literal: true

require "test_helper"
require "support/mixed_packages_test_case"

class VersionCommitPackagesMixedTest < MixedPackagesTestCase
  def test_releases_the_one_and_writes_the_version_of_the_other
    release

    assert_equal [WRITTEN, ["receipt/v1.3.0"]], [pushed, released]
  end

  def test_writes_the_version_of_the_other_when_the_release_fails
    github.define_singleton_method(:publish_release) { |**| raise Cutter::GitHub::Error, "GitHub answered 500" }
    release

    assert_equal [WRITTEN, []], [pushed, released]
  end

  def test_says_which_version_it_does_not_release
    release

    assert_includes annotations, "::notice::the version files at 4f2a9c1 don't all state 0.4.0: #{INVOICE_GEM} " \
                                 "states 0.3.2, so Cutter doesn't release invoice/v0.4.0 from 4f2a9c1: it wrote " \
                                 "invoice/v0.4.0 into them in c0ffee1 on trunk, and started ci.yml there\n"
  end
end
