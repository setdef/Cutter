# frozen_string_literal: true

require "test_helper"
require "support/lockfile_texts"
require "support/version_commit_test_case"

class VersionCommitLockfileTest < VersionCommitTestCase
  LOCKED = <<~YAML
    version-files:
      - path: lib/invoice/version.rb
        kind: version.rb
      - path: Gemfile.lock
        kind: Gemfile.lock
        name: invoice
  YAML
  # As a Bundler that writes no CHECKSUMS section leaves it.
  LOCKFILE = LockfileTexts::GEMFILE_LOCK.sub(/^\nCHECKSUMS.*\z/m, "")

  def test_writes_the_version_into_a_lockfile_with_no_checksums_section
    hold_and_tip
    run_untagged

    assert_equal([LOCKFILE.sub("invoice (0.3.2)", "invoice (0.4.0)")],
                 checkout.pushed.map { it.files["Gemfile.lock"] })
  end

  private

  def hold_and_tip
    old = version("0.3.2")
    held(files: HELD.fetch(:files).merge([".config/cutter.yml", SHA] => LOCKED, [GEM, SHA] => old,
                                         ["Gemfile.lock", SHA] => LOCKFILE))
    tip({ GEM => old, "Gemfile.lock" => LOCKFILE })
  end
end
