# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandLinesTest < PrepareTestCase
  FIXED = "## [Unreleased]\n\n### Fixed\n\n- A crash on an empty invoice.\n"
  ADDED = "## [Unreleased]\n\n### Added\n\n- `invoice send`.\n"
  NESTED = "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n  " \
           "- {prefix: invoice/pdf/, changelog: invoice/pdf/CHANGELOG.md}\n"

  def test_releases_a_fix_from_a_branch_for_a_version_below_one
    line("release/0.11", "v0.11.0", { "CHANGELOG.md" => FIXED })

    assert_equal ["0.11.1", ["chore: release v0.11.1"]], [outputs.fetch("version"), subjects]
  end

  def test_releases_only_fixes_from_a_release_branch
    line("release/1.0", "v1.0.0", { "CHANGELOG.md" => ADDED })

    assert_equal ["", []], [outputs.fetch("version"), subjects]
  end

  def test_releases_a_fix_of_one_package_from_its_release_branch
    line("invoice/release/1.0", "invoice/v1.0.0",
         { ".config/cutter.yml" => NESTED, "invoice/CHANGELOG.md" => FIXED, "invoice/pdf/CHANGELOG.md" => FIXED })

    assert_equal ['{"invoice/":"1.0.1"}', ["chore: release invoice/v1.0.1"]], [outputs.fetch("versions"), subjects]
  end

  def test_counts_each_package_on_from_its_own_tags_when_one_prefix_is_inside_another
    held({ ".config/cutter.yml" => NESTED, "invoice/CHANGELOG.md" => FIXED, "invoice/pdf/CHANGELOG.md" => FIXED },
         tags: { "invoice/v0.3.0" => RELEASED, "invoice/pdf/v2.1.0" => RELEASED },
         releases: %w[invoice/v0.3.0 invoice/pdf/v2.1.0])
    prepare

    assert_equal '{"invoice/":"0.3.1","invoice/pdf/":"2.1.1"}', outputs.fetch("versions")
  end

  private

  def line(branch, tag, files)
    held({ "lib/version.rb" => nil, **files },
         trunk: [RELEASED], branches: { branch => [RELEASED, TIP] }, tags: { tag => RELEASED },
         releases: [tag], changed: { TIP => ["lib/invoice.rb"] })
    prepare("GITHUB_REF_NAME" => branch)
  end

  def subjects = pushed.map { it.message.lines.first.chomp }
end
