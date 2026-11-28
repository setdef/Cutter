# frozen_string_literal: true

require "uri"
require "support/step_environment"

# The answers GitHub gives, through a GitHubStandIn, while Cutter releases
# v0.4.0 of acme/invoice from run 7: shaped like the answers GitHub's REST
# API documents, cut to the fields Cutter reads.
class CannedRelease
  REPO = "/repos/acme/invoice"
  JOBS = "GET #{REPO}/actions/runs/7/jobs?filter=latest&per_page=100".freeze
  UPLOADS = "/uploads/5"

  def initialize(stand_in)
    @stand_in = stand_in
  end

  # Answers that v0.4.0 points at an object of `type`: `tag` for an annotated
  # tag, `commit` for a lightweight one.
  def tag(type)
    @stand_in.on("GET #{REPO}/git/ref/tags/v0.4.0", { object: { type:, sha: "a" * 40 } })
  end

  # Answers that the tag object `tag`'s ref names, `a` repeated, points at an
  # object of `type` with the SHA `sha`.
  def tag_target(type, sha)
    @stand_in.on("GET #{REPO}/git/tags/#{'a' * 40}", { object: { type:, sha: } })
  end

  # Answers with `jobs`, each `[id, name, conclusion]`.
  def jobs(*jobs)
    @stand_in.on(JOBS, { jobs: jobs.map { |id, name, conclusion| { id:, name:, conclusion: } } })
  end

  # Answers every request of a release of v0.4.0, an annotated tag, but the
  # request for the run's jobs, which it answers with a 500 whose body holds
  # the token, which a run that fails mustn't write.
  def failing_release
    release("tag")
    @stand_in.on(JOBS, { message: "secret-token" }, 500)
  end

  # Answers that the run uploaded `count` artifacts named `name`.
  def artifacts(name, count)
    artifacts = Array.new(count) { |index| { id: index + 1, name: } }
    @stand_in.on("GET #{REPO}/actions/runs/7/artifacts?#{URI.encode_www_form(name:)}",
                 { total_count: count, artifacts: })
  end

  # Answers every request of a release of v0.4.0, which points at an object
  # of `tag_type` on trunk, from a run whose other job passed, with one gem.
  def release(tag_type)
    tag(tag_type)
    tag_target("commit", StepEnvironment::SHA)
    @stand_in.on("GET #{REPO}/compare/#{StepEnvironment::SHA}...trunk?per_page=1", { status: "ahead" })
    jobs([1, "test", "success"], [9, "release / release", nil])
    publishing("invoice-0.4.0.gem", "SHA256SUMS")
  end

  # Answers the requests that publish a release with files named `names`.
  # Each upload's answer gives the name GitHub stores the file under: the
  # one it was sent under, unless `stored` maps it to another.
  def publishing(*names, stored: {})
    @stand_in.on("POST #{REPO}/releases", { id: 5, upload_url: "#{@stand_in.url}#{UPLOADS}{?name,label}" }, 201)
    names.each do |name|
      @stand_in.on("POST #{UPLOADS}?#{URI.encode_www_form(name:)}", { name: stored.fetch(name, name) }, 201)
    end
    @stand_in.on("PATCH #{REPO}/releases/5")
  end
end
