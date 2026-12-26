# frozen_string_literal: true

require "support/version_commit_test_case"

class VersionPerPushTestCase < VersionCommitTestCase
  # acme/invoice's settings file gives its version file and a per-push
  # workflow.
  SETTINGS = "#{VersionCommitTestCase::SETTINGS}build-cop:\n  per-push-workflow: per-push.yml\n".freeze
  FILES = HELD.fetch(:files).merge([".config/cutter.yml", SHA] => SETTINGS, [GEM, SHA] => %(VERSION = "0.3.2"\n)).freeze
  BOTH = [["ci.yml", "trunk"], ["per-push.yml", "trunk"]].freeze

  def initialize(name)
    super
    held(files: FILES)
    tip({ GEM => FILES.fetch([GEM, SHA]) })
  end
end
