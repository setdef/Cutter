# frozen_string_literal: true

require "support/canned_app"
require "support/canned_release"
require "support/canned_workflows"
require "support/invoice_repository"

class CannedUntagged < CannedRelease
  # acme/invoice at v0.3.2, the release before the commit that a run for
  # trunk releases, which no tag is on yet.
  HELD = InvoiceRepository::HELD.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED }).freeze

  def answer(tree)
    repository
    tag(tree)
    CannedApp.answer(stand_in)
    tip(InvoiceRepository::TAGGED)
  end

  def tip(sha)
    stand_in.on("GET #{REPO}/git/ref/heads/trunk", { object: { type: "commit", sha: } })
  end

  private

  def repository
    history
    tags_and_changelogs(HELD)
    jobs([1, "test", "success"], [9, "release / release", nil])
    publishing("invoice-0.4.0.gem", "SHA256SUMS")
  end

  def tag(tree)
    stand_in.on("POST #{REPO}/git/tags", { sha: "d" * 40 }, 201)
    stand_in.on("POST #{REPO}/git/refs", { ref: "refs/tags/v0.4.0" }, 201)
    CannedWorkflows.answer(stand_in, InvoiceRepository::TAGGED, tree)
  end
end
