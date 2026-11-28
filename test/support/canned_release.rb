# frozen_string_literal: true

require "uri"
require "support/invoice_repository"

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

  # The GitHubStandIn that gives the answers, for a class of this one to
  # give more.
  # @dynamic stand_in
  attr_reader :stand_in
  protected :stand_in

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

  # Answers that the run uploaded `count` artifacts named `name`.
  def artifacts(name, count)
    artifacts = Array.new(count) { |index| { id: index + 1, name: } }
    @stand_in.on("GET #{REPO}/actions/runs/7/artifacts?#{URI.encode_www_form(name:)}",
                 { total_count: count, artifacts: })
  end

  # Answers every request of a release of v0.4.0, which points at an object
  # of `tag_type` on trunk, from a run whose other job passed, with one gem,
  # in InvoiceRepository.
  def release(tag_type)
    tag(tag_type)
    tag_target("commit", InvoiceRepository::TAGGED)
    jobs([1, "test", "success"], [9, "release / release", nil])
    history
    publishing("invoice-0.4.0.gem", "SHA256SUMS")
  end

  # Answers that `base` comes before `head`.
  def compare(base, head)
    @stand_in.on("GET #{REPO}/compare/#{base}...#{head}?per_page=1", { status: "ahead" })
  end

  # Answers with InvoiceRepository's history: its trunk, its tags, its
  # release of v0.3.2, and its changelog at each commit.
  def history
    compare(InvoiceRepository::TAGGED, "trunk")
    compare(InvoiceRepository::RELEASED, InvoiceRepository::TAGGED)
    @stand_in.on("GET #{REPO}/releases/tags/v0.3.2", { id: 4 })
    tags_and_changelogs
  end

  # Answers with InvoiceRepository's tags, and its changelog at each commit.
  def tags_and_changelogs
    @stand_in.on("GET #{REPO}/tags?per_page=100",
                 InvoiceRepository::HELD.fetch(:tags).map { |name, sha| { name:, commit: { sha: } } })
    InvoiceRepository::HELD.fetch(:files).each do |(path, sha), text|
      @stand_in.on("GET #{REPO}/contents/#{path}?ref=#{sha}", { encoding: "base64", content: [text].pack("m") })
    end
  end

  # Answers the requests that publish a release with files named `names`,
  # after a look at the repository's releases that finds no draft. Each
  # upload's answer gives the name GitHub stores the file under: the
  # one it was sent under, unless `stored` maps it to another.
  def publishing(*names, stored: {})
    @stand_in.on("GET #{REPO}/releases?per_page=100", [])
    draft
    names.each { |name| upload(name, stored.fetch(name, name)) }
    @stand_in.on("PATCH #{REPO}/releases/5")
  end

  private

  # Answers that the draft, release 5, was created.
  def draft
    upload_url = "#{@stand_in.url}#{UPLOADS}{?name,label}"
    @stand_in.on("POST #{REPO}/releases", { id: 5, tag_name: "v0.4.0", upload_url: }, 201)
  end

  # Answers that the file sent as `name` was stored as `stored`.
  def upload(name, stored) = @stand_in.on("POST #{UPLOADS}?#{URI.encode_www_form(name:)}", { name: stored }, 201)
end
