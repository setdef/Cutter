# frozen_string_literal: true

require "time"
require "support/step_environment"
require "support/winget_answers"

class MicrosoftAnswers
  NOW = Time.utc(2026, 12, 26, 12, 0, 0)
  OWN = "/repos/acme/invoice"
  MAIN = "cutter/Acme.Invoice"
  LABELED = { "event" => "labeled", "label" => { "name" => "Internal-Error" } }.freeze

  def self.ago(hours) = (NOW - (hours * 3600)).iso8601

  def self.closed(hours, *labels)
    { "state" => "closed", "closed_at" => ago(hours), "labels" => labels.map { { "name" => it } } }
  end

  MERGED = { **closed(1), "merged_at" => ago(1) }.freeze

  def self.labeled(name) = { "labels" => [{ "name" => name }] }

  def initialize(stand_in)
    # What GitHub says of a project's release v0.4.0, of the run that published
    # it, and of the request that adds it. Times are in hours before NOW.
    @stand_in = stand_in
  end

  def settle
    @stand_in.raw("GET #{OWN}/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}",
                  "winget: {package: Acme.Invoice, account: acme-bot}\n")
    list("v0.4.0" => 48)
    WinGetAnswers.new(@stand_in).asked(MAIN)
    ran
  end

  def list(releases)
    listed = releases.map { |tag, hours| { "tag_name" => tag, "published_at" => MicrosoftAnswers.ago(hours) } }
    @stand_in.on("GET #{OWN}/releases?per_page=100", listed)
  end

  def ran(created: 48, actor: "sam", **job)
    @stand_in.on("GET #{OWN}/commits/v0.4.0", { "sha" => "4f2a9c1" })
    pushed([{ "id" => 7, "created_at" => MicrosoftAnswers.ago(created), "actor" => { "login" => actor } }])
    goes_on("completed")
    held({ "started_at" => MicrosoftAnswers.ago(47), "conclusion" => "success", **job.transform_keys(&:to_s) })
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

  def asked(*requests, branch: MAIN, version: "0.4.0")
    pulls = requests.map { { **WinGetAnswers::PULL, "state" => "open", **it } }
    WinGetAnswers.new(@stand_in).asked(branch, *pulls)
    adds(version)
  end

  def adds(version)
    path = "#{WinGetAnswers::FOLDER}/#{version}/Acme.Invoice.yaml"
    @stand_in.on("GET #{WinGetAnswers::THERE}/pulls/7/files?per_page=100", [{ "filename" => path }])
  end

  def failed(*hours)
    asked(MicrosoftAnswers.labeled("Internal-Error"))
    events = hours.map { { **LABELED, "created_at" => MicrosoftAnswers.ago(it) } }
    @stand_in.on("GET #{WinGetAnswers::THERE}/issues/7/events?per_page=100", [{ "event" => "mentioned" }, *events])
  end
end
