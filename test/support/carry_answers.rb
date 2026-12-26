# frozen_string_literal: true

require "support/canned_release"
require "support/step_environment"

class CarryAnswers
  REPO = CannedRelease::REPO

  def initialize(stand_in, line, released)
    # What GitHub answers a run of the carry step that released 1.1.0 from
    # trunk, onto release/1.0, whose tip passed.
    @stand_in = stand_in
    @line = line
    @released = released
  end

  def give
    answer_release
    answer_line
    %w[ci.yml per-push.yml].each { answer_start(it) }
  end

  private

  def answer_release
    # A backport policy that keeps the newest line below trunk's living.
    @stand_in.raw("GET #{REPO}/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}",
                  "backports:\n  fixed:\n    - newest-minors: 1\n" \
                  "build-cop:\n  per-push-workflow: per-push.yml\n")
    answer_tags("v1.0.0" => @line, "v1.1.0" => @released)
    on("compare/#{@released}...trunk?per_page=1", { status: "identical" })
    on("compare/#{@released}...release/1.0?per_page=100", { commits: [] })
  end

  def answer_start(workflow) = @stand_in.on("POST #{REPO}/actions/workflows/#{workflow}/dispatches", {}, 204)

  def answer_line
    on("git/matching-refs/heads/release/?per_page=100", [{ ref: "refs/heads/release/1.0", object: { sha: @line } }])
    on("actions/workflows/ci.yml/runs?", { workflow_runs: [{ status: "completed", conclusion: "success" }] })
    on("compare/#{@line}...#{@released}?per_page=1", { status: "ahead" })
    on("git/ref/heads/release/1.0", { object: { sha: @line } })
  end

  def answer_tags(tags) = on("tags?per_page=100", tags.map { |name, sha| { name:, commit: { sha: } } })

  def on(path, body) = @stand_in.on("GET #{REPO}/#{path}", body)
end
