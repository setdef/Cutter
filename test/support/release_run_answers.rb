# frozen_string_literal: true

class ReleaseRunAnswers
  OWN = "/repos/acme/invoice"

  def self.made(tag = "v0.4.0")
    "chore: release #{tag}\n\nhttps://github.com/acme/invoice/actions/runs/7 made this commit.\n"
  end

  def self.run(created: 48, actor: "sam")
    { "id" => 7, "created_at" => MicrosoftAnswers.ago(created), "actor" => { "login" => actor } }
  end

  def initialize(stand_in)
    # What GitHub says of run 7, which released v0.4.0, and of its winget job.
    # Times are in hours before MicrosoftAnswers::NOW.
    @stand_in = stand_in
  end

  def ran(created: 48, actor: "sam", **job)
    committed(ReleaseRunAnswers.made)
    # GitHub lists a run under the commit that started it, so none under the
    # commit that Cutter made in the run and tagged.
    pushed([])
    @stand_in.on("GET #{OWN}/actions/runs/7", ReleaseRunAnswers.run(created:, actor:))
    goes_on("completed")
    held({ "started_at" => MicrosoftAnswers.ago(47), "conclusion" => "success", **job.transform_keys(&:to_s) })
  end

  def committed(message)
    @stand_in.on("GET #{OWN}/commits/v0.4.0", { "sha" => "4f2a9c1", "commit" => { "message" => message } })
  end

  def pushed(runs)
    path = "GET #{OWN}/actions/workflows/ci.yml/runs?head_sha=4f2a9c1&per_page=100&event="
    @stand_in.on("#{path}push", { "workflow_runs" => runs })
    @stand_in.on("#{path}workflow_dispatch", { "workflow_runs" => [] })
  end

  def goes_on(status = "queued")
    @stand_in.on("GET #{OWN}/actions/workflows/ci.yml/runs?per_page=30",
                 { "workflow_runs" => [{ "status" => status }] })
  end

  def held(job)
    job = { "id" => 70, "name" => "winget / winget", **job }
    @stand_in.on("GET #{OWN}/actions/runs/7/jobs?filter=latest&per_page=30",
                 { "jobs" => [{ "id" => 69, "name" => "release / release", "conclusion" => "success" }, job] })
  end
end
