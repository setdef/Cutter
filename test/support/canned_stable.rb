# frozen_string_literal: true

require "support/canned_app"
require "support/canned_release"
require "support/invoice_repository"

class CannedStable < CannedRelease
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED
  # acme/invoice with v1.0.0 tagged on the commit the run built, after
  # v0.3.2, where stable points.
  HELD = InvoiceRepository::HELD.merge(tags: { "v0.3.2" => RELEASED, "v1.0.0" => TAGGED }).freeze

  def answer(tree)
    record
    move(tree)
    CannedApp.answer(stand_in)
  end

  private

  def record
    tags_and_changelogs(HELD)
    compare(RELEASED, TAGGED)
    compare(TAGGED, "trunk")
    stand_in.on("GET #{REPO}/releases/tags/v0.3.2", { id: 4 })
    stand_in.on("POST #{REPO}/actions/workflows/ci.yml/dispatches", {}, 204)
  end

  def move(tree)
    stand_in.on("GET #{REPO}/git/ref/heads/stable", { object: { type: "commit", sha: RELEASED } })
    stand_in.on("PATCH #{REPO}/git/refs/heads/stable", { ref: "refs/heads/stable" })
    # .github lists a workflow folder of one tree on the default branch, and
    # of `tree` at the released commit.
    stand_in.on("GET #{REPO}/contents/.github?ref=#{TAGGED}", [{ name: "workflows", type: "dir", sha: tree * 40 }])
    stand_in.on("GET #{REPO}/contents/.github", [{ name: "workflows", type: "dir", sha: "a" * 40 }])
  end
end
