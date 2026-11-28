# frozen_string_literal: true

require "support/canned_release"
require "support/github_stand_in"
require "support/patch_repository"
require "support/release_run"

module PatchReleaseRun
  REPO = CannedRelease::REPO
  TAG = "a" * 40
  # GitHub's answers for the run of v1.0.1 on release/1.0, besides the tags,
  # the changelogs, the jobs, and the publishing. The tagged commit isn't on
  # trunk, so GitHub answers its comparison with trunk with 404.
  ANSWERS = {
    "GET #{REPO}/git/ref/tags/v1.0.1" => { object: { type: "tag", sha: TAG } },
    "GET #{REPO}/git/tags/#{TAG}" => { object: { type: "commit", sha: PatchRepository::TAGGED } },
    "GET #{REPO}/compare/#{PatchRepository::TAGGED}...#{PatchRepository::BRANCH}?per_page=1" => { status: "identical" },
    "GET #{REPO}/compare/#{PatchRepository::RELEASED}...#{PatchRepository::TAGGED}?per_page=1" => { status: "ahead" },
    "GET #{REPO}/releases/tags/v1.0.0" => { id: 3 }
  }.freeze

  def self.run = @run ||= GitHubStandIn.open { answered(it) }

  def self.answered(stand_in)
    answer(CannedRelease.new(stand_in))
    ANSWERS.each { |line, body| stand_in.on(line, body) }
    out, err, status = ReleaseRun.execute(stand_in.url, "secret-token", "GITHUB_REF_NAME" => "v1.0.1")
    ReleaseRun.new(status.exitstatus, out, err, stand_in.requests)
  end

  def self.answer(canned)
    canned.tags_and_changelogs(PatchRepository::HELD)
    canned.jobs([1, "test", "success"], [9, "release / release", nil])
    canned.publishing("invoice-0.4.0.gem", "SHA256SUMS")
  end
end
