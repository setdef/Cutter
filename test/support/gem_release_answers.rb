# frozen_string_literal: true

require "time"

class GemReleaseAnswers
  NOW = Time.utc(2027, 1, 10, 12, 0, 0)
  OWN = "/repos/acme/invoice"
  WAITS = { "name" => "Leave what waits to the build cop", "conclusion" => "success" }.freeze

  def self.ago(hours) = (NOW - (hours * 3600)).iso8601

  def self.release(tag, hours, file = "invoice.gem")
    { "tag_name" => tag, "published_at" => ago(hours), "assets" => [{ "name" => file }] }
  end

  def initialize(stand_in)
    # What GitHub says of releases of acme/invoice, and of the runs that made
    # them. Each run's rubygems job has ten times the run's number as its ID.
    # Times are in hours before NOW.
    @stand_in = stand_in
    on("actions/workflows/ci.yml/runs?per_page=30", { "workflow_runs" => [{ "status" => "completed" }] })
  end

  def list(*releases) = on("releases?per_page=100", releases)

  def tags(commits)
    on("tags?per_page=100", commits.map { |tag, sha| { "name" => tag, "commit" => { "sha" => sha } } })
  end

  def goes_on = on("actions/workflows/ci.yml/runs?per_page=30", { "workflow_runs" => [{ "status" => "queued" }] })

  def ran(tag, run, **job)
    made(tag, run)
    held(run, job)
    @stand_in.on("POST #{OWN}/actions/jobs/#{run * 10}/rerun")
  end

  def release(hours: 3, **job)
    published("v0.4.0" => [hours, "sha7"])
    ran("v0.4.0", 7, **job)
  end

  def published(releases)
    list(*releases.map { |tag, (hours, _)| GemReleaseAnswers.release(tag, hours) })
    tags(releases.transform_values(&:last))
  end

  private

  def made(tag, run)
    url = "https://github.com/acme/invoice/actions/runs/#{run}"
    message = "chore: release #{tag}\n\n#{url} made this commit.\n"
    on("commits/#{tag}", { "sha" => "sha#{run}", "commit" => { "message" => message } })
    on("actions/runs/#{run}", { "id" => run, "created_at" => GemReleaseAnswers.ago(30), "actor" => nil })
  end

  def held(run, job)
    job = { "id" => run * 10, "name" => "rubygems / rubygems", "conclusion" => "success",
            "started_at" => GemReleaseAnswers.ago(2), "steps" => [WAITS], **job.transform_keys(&:to_s) }
    on("actions/runs/#{run}/jobs?filter=latest&per_page=30", { "jobs" => [job] })
  end

  def on(path, body) = @stand_in.on("GET #{OWN}/#{path}", body)
end
