# frozen_string_literal: true

require "support/issue_changes"
require "support/patch_record_test_case"

class RecordPerPushTestCase < PatchRecordTestCase
  include IssueChanges

  # acme/invoice's v1.0.1, recorded on release/1.0 and on trunk, whose
  # settings file gives a per-push workflow.
  VARIABLES = PatchRecordTestCase::VARIABLES.merge("CUTTER_ISSUES" => "true").freeze
  SETTINGS = "build-cop:\n  per-push-workflow: per-push.yml\n"
  FILES = PatchRepository::HELD.fetch(:files).merge([".config/cutter.yml", PatchRepository::TAGGED] => SETTINGS).freeze
  HELD = PatchRepository::HELD.merge(files: FILES).freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**HELD)
  end

  private

  def starts = started.map { [it.workflow, it.branch] }
end
