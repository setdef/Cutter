# frozen_string_literal: true

require "support/version_commit_test_case"

class CutTestCase < VersionCommitTestCase
  # A run for trunk at 4f2a9c1, whose version file states 0.3.2, in which the
  # cut workflow made CUT, a commit on 4f2a9c1 with v0.4.0 in the file. A
  # test may change the files that CUT writes, or its subject and parents.
  CUT = "7c6b5a4#{'0' * 33}".freeze
  SUBJECT = "chore: write v0.4.0 into the version files"
  PARTED = "7c6b5a4 isn't 4f2a9c1 with nothing but versions written into its version files: "
  # The files of the run's commit, but its version file.
  FILES = { ".config/cutter.yml" => SETTINGS, "README.md" => "# Invoice\n",
            "CHANGELOG.md" => InvoiceChangelog::TAGGED }.freeze

  def initialize(name)
    super
    @files = { GEM => version("0.4.0") }
    @commit = [SUBJECT, [SHA]]
    @cut = {}
  end

  private

  def writes(files) = @files = files

  def made_as(message, parent) = @commit = [message, [parent]]

  def cut(**state) = @cut = state

  def run_cut(record = {})
    hold_cut
    run_untagged({}, record: { cut: CUT, **record })
  end

  def hold_cut
    parent = { **self.class::FILES, GEM => version("0.3.2") }
    held(files: HELD.fetch(:files).merge(at(SHA, parent), at(CUT, parent.merge(@files))), commits: { CUT => @commit },
         **@cut)
  end

  def at(commit, files) = files.transform_keys { [it, commit] }

  def assert_parted(fault)
    run_cut

    assert_released_nothing_and_warns("#{PARTED}#{fault}, so Cutter releases nothing from it")
  end
end
