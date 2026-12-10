# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenDeclaredTest < ProvenTestCase
  SETTINGS = "changelog: CHANGELOG.md\nversion-from: {path: VERSION, before: \"\", after: \"\"}\n"
  LISTED = "## [Unreleased]\n\n### Added\n\n- A build for aarch64 Linux.\n"
  RECORDED = "## [Unreleased]\n\n## [4.1.0-2] - 2026-12-09\n\n### Added\n\n- A build for aarch64 Linux.\n"

  def test_proves_the_record_commit_of_a_build
    hold(Cutter::CutterCommit.record("v4.1.0-2").to_s,
         { PARENT => { settings_file => SETTINGS, "CHANGELOG.md" => LISTED },
           SHA => { settings_file => SETTINGS, "CHANGELOG.md" => RECORDED } })

    assert_proven("it records v4.1.0-2 in CHANGELOG.md and changes nothing else")
  end
end
