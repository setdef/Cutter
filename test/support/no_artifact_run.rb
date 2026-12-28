# frozen_string_literal: true

require "support/canned_release"
require "support/release_run"

module NoArtifactRun
  # Two runs of `exe/release` for a tag, each made once for all the tests that
  # read it: one that leaves the artifact input out, and one that names an
  # artifact the run uploaded no file of. The download step is skipped for no
  # artifact, so no folder exists.
  NOTHING_DOWNLOADED = { "CUTTER_ARTIFACT" => "", "CUTTER_ARTIFACT_PATH" => "/no/such/folder" }.freeze
  NAMED_NOTHING = { "CUTTER_ARTIFACT_PATH" => "/no/such/folder" }.freeze

  def self.without_files
    @without_files ||= ReleaseRun.against("secret-token", CannedRelease, NOTHING_DOWNLOADED) do |canned|
      canned.release_of("tag")
    end
  end

  def self.named_but_empty
    @named_but_empty ||= ReleaseRun.against("secret-token", CannedRelease, NAMED_NOTHING) do |canned|
      canned.release("tag")
      canned.artifacts("release", 0)
    end
  end
end
