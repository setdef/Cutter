# frozen_string_literal: true

class CannedBuildCop
  # The answers are shaped like those GitHub's REST API documents, cut to the
  # fields Cutter reads, for a trunk that passed on the commit `passed` and
  # failed twice on the commit after it, `broke`. The build cop tried `passed`
  # again on its `bisect/` branch, where it passed while `broke` failed.
  REPO = "/repos/acme/invoice"
  PAGE = "https://github.com/acme/invoice/actions/runs"
  DISPATCH = "POST #{REPO}/actions/workflows/ci.yml/dispatches".freeze

  # The job that failed on `broke`, and again from when it passed on `passed`.
  TEST = { id: 1, name: "test", steps: [{}], runner_name: "GitHub Actions 2", started_at: "2026-11-28T14:20:00Z",
           completed_at: "2026-11-28T14:25:00Z" }.freeze

  # When it failed first.
  FIRST = { started_at: "2026-11-28T14:10:00Z", completed_at: "2026-11-28T14:15:00Z" }.freeze

  def self.ci_run(id, sha, **fields)
    { id:, event: "push", head_branch: "trunk", head_sha: sha, run_attempt: 1, conclusion: "success",
      created_at: "2026-11-28T14:0#{id}:00Z", html_url: "#{PAGE}/#{id}", **fields }
  end

  def initialize(stand_in, broke:, passed:, file: "lib/invoice.rb")
    @stand_in = stand_in
    @broke = broke
    @passed = passed
    # The file GitHub says `broke` changes.
    @file = file
  end

  def answer
    runs
    jobs
    commits
    @stand_in.on(DISPATCH, {}, 204)
  end

  private

  def runs
    failed = CannedBuildCop.ci_run(2, @broke, conclusion: "failure", run_attempt: 2)
    # The query holds the time the run started, so any query gets the runs.
    @stand_in.on("GET #{REPO}/actions/workflows/ci.yml/runs?",
                 { workflow_runs: [tried, failed, CannedBuildCop.ci_run(1, @passed)] })
    @stand_in.on("GET #{REPO}/git/ref/heads/trunk", { object: { sha: @broke } })
    @stand_in.on("GET #{REPO}/tags?per_page=100", [])
    @stand_in.on("GET #{REPO}/git/matching-refs/heads/bisect/?per_page=100", [])
  end

  def tried = CannedBuildCop.ci_run(3, @passed, head_branch: "bisect/#{@passed}")

  def jobs
    passes = { **TEST, conclusion: "success" }
    fails = { **TEST, conclusion: "failure" }
    { "1/attempts/1" => passes, "2/attempts/1" => { **fails, **FIRST }, "2/attempts/2" => fails,
      "3/attempts/1" => passes }.each do |of, job|
      @stand_in.on("GET #{REPO}/actions/runs/#{of}/jobs?per_page=30", { jobs: [job] })
    end
  end

  def commits
    @stand_in.on("GET #{REPO}/compare/#{@passed}...#{@broke}?per_page=100",
                 { commits: [{ sha: @broke, commit: { message: "feat: writes CSV" }, parents: [{ sha: @passed }] }] })
    # Cutter has made none of trunk's.
    @stand_in.on("GET #{REPO}/commits?", [])
    @stand_in.on("GET #{REPO}/compare/#{@broke}...trunk?per_page=100", { commits: [] })
    @stand_in.on("GET #{REPO}/commits/#{@broke}?per_page=100", { files: [{ filename: @file }] })
  end
end
