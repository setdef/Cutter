# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandKindsTest < PrepareTestCase
  PACKAGES = "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n  " \
             "- {prefix: receipt/, changelog: receipt/CHANGELOG.md}\n"
  BETAS = { ".config/cutter.yml" => "breaking: pre-release\n", "lib/version.rb" => "VERSION = \"1.4.0\"\n" }.freeze
  BETA = "3e1d2c4".ljust(40, "0").freeze

  def test_makes_one_commit_for_every_package_with_something_new
    packages("invoice" => InvoiceChangelog::TAGGED, "receipt" => InvoiceChangelog::TAGGED)
    prepare

    assert_equal ["chore: release invoice/v0.1.0, receipt/v0.1.0", '{"invoice/":"0.1.0","receipt/":"0.1.0"}', ""],
                 [made.message.lines.first.chomp, *outputs.values_at("versions", "version")]
  end

  def test_leaves_out_a_package_with_nothing_new
    packages("invoice" => InvoiceChangelog::TAGGED, "receipt" => "## [Unreleased]\n")
    prepare

    assert_equal ["0.1.0", '{"invoice/":"0.1.0"}'], outputs.values_at("version", "versions")
  end

  def test_leaves_the_changelog_of_a_beta_as_it_is
    beta
    prepare

    assert_equal ["2.0.0-beta.1", InvoiceChangelog::TAGGED, "VERSION = \"2.0.0.pre.beta.1\"\n"],
                 [outputs.fetch("version"), *made.files.values_at("CHANGELOG.md", "lib/version.rb")]
  end

  def test_releases_the_major_version_once_the_setting_for_betas_is_gone
    # The files state the beta before.
    beta = "VERSION = \"2.0.0.pre.beta.2\"\n"
    held({ "lib/version.rb" => beta },
         before: "VERSION = \"1.4.0\"\n", releases: %w[v1.4.0 v2.0.0-beta.2], trunk: [RELEASED, BETA, TIP],
         tags: { "v1.4.0" => RELEASED, "v2.0.0-beta.2" => BETA })
    prepare

    stated, changelog = made.files.values_at("lib/version.rb", "CHANGELOG.md")

    assert_equal ["2.0.0", "VERSION = \"2.0.0\"\n", "## [2.0.0] - 2026-11-27\n"],
                 [outputs.fetch("version"), stated, changelog.lines.grep(/## \[2/).first]
  end

  def test_releases_a_fix_from_a_release_branch
    fixes
    prepare("GITHUB_REF_NAME" => "release/1.0")

    assert_equal ["1.0.1", "## [1.0.1] - 2026-11-27\n"],
                 [outputs.fetch("version"), made.files.fetch("CHANGELOG.md").lines.grep(/## \[1/).first]
  end

  def test_releases_nothing_and_succeeds_when_github_fails
    outage

    assert_equal 0, prepare
    assert_left_alone("a later run for trunk releases what this one left")
  end

  def test_files_no_issue_for_an_outage
    outage
    prepare

    assert_empty tracker.changes
  end

  private

  def outage
    error = Cutter::GitHub::Error.answered("GET /repos/acme/invoice/commits", 502)
    scene.github.define_singleton_method(:recent_commits) { |_tip| raise error }
  end

  def packages(changelogs)
    files = changelogs.to_h { |name, text| ["#{name}/CHANGELOG.md", text] }
    held({ ".config/cutter.yml" => PACKAGES, **files }, tags: {}, releases: [])
  end

  def beta
    held(BETAS, tags: { "v1.4.0" => RELEASED }, releases: ["v1.4.0"])
  end

  def fixes
    fixed = "## [Unreleased]\n\n### Fixed\n\n- A crash on an empty invoice.\n"
    held({ "CHANGELOG.md" => fixed, "lib/version.rb" => "VERSION = \"1.0.0\"\n" },
         trunk: [RELEASED], branches: { "release/1.0" => [RELEASED, TIP] }, tags: { "v1.0.0" => RELEASED },
         releases: ["v1.0.0"], changed: { TIP => ["lib/invoice.rb"] })
  end
end
