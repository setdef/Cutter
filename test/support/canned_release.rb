# frozen_string_literal: true

require "uri"
require "support/canned_files"
require "support/invoice_repository"

class CannedRelease
  # The answers are shaped like those GitHub's REST API documents, cut to the
  # fields Cutter reads.
  REPO = "/repos/acme/invoice"
  JOBS = "GET #{REPO}/actions/runs/7/jobs?filter=latest&per_page=30".freeze
  UPLOADS = "/uploads/5"

  def initialize(stand_in)
    @stand_in = stand_in
  end

  # The GitHubStandIn that gives the answers, for a class of this one to
  # give more.
  # @dynamic stand_in
  attr_reader :stand_in
  protected :stand_in

  def tag(type)
    @stand_in.on("GET #{REPO}/git/ref/tags/v0.4.0", { object: { type:, sha: "a" * 40 } })
  end

  def tag_target(type, sha)
    @stand_in.on("GET #{REPO}/git/tags/#{'a' * 40}", { object: { type:, sha: } })
  end

  def jobs(*jobs)
    @stand_in.on(JOBS, { jobs: jobs.map { |id, name, conclusion| { id:, name:, conclusion: } } })
  end

  def artifacts(name, count)
    artifacts = Array.new(count) { |index| { id: index + 1, name: } }
    @stand_in.on("GET #{REPO}/actions/runs/7/artifacts?#{URI.encode_www_form(name:)}",
                 { total_count: count, artifacts: })
  end

  def release(tag_type) = release_of(tag_type, "invoice-0.4.0.gem", "SHA256SUMS")

  def release_of(tag_type, *names)
    # Publishes the files `names`, none for no names.
    tag(tag_type)
    tag_target("commit", InvoiceRepository::TAGGED)
    jobs([1, "test", "success"], [9, "release / release", nil])
    history
    publishing(*names)
  end

  def compare(base, head)
    @stand_in.on("GET #{REPO}/compare/#{base}...#{head}?per_page=1", { status: "ahead" })
  end

  def history
    compare(InvoiceRepository::TAGGED, "trunk")
    compare(InvoiceRepository::RELEASED, InvoiceRepository::TAGGED)
    @stand_in.on("GET #{REPO}/releases/tags/v0.3.2", { id: 4 })
    tags_and_changelogs
  end

  def tags_and_changelogs(held = InvoiceRepository::HELD)
    @stand_in.on("GET #{REPO}/tags?per_page=100", held.fetch(:tags).map { |name, sha| { name:, commit: { sha: } } })
    CannedFiles.new(@stand_in, REPO).hold(held.fetch(:files))
    # A run for a release line looks whether the mainline branch is there.
    @stand_in.on("GET #{REPO}/git/ref/heads/trunk", { object: { type: "commit", sha: InvoiceRepository::TAGGED } })
  end

  def publishing(*names, stored: {})
    @stand_in.on("GET #{REPO}/releases?per_page=100", [])
    draft
    # GitHub's answer to an upload gives the name it stores the file under,
    # which may not be the one it was sent under.
    names.each { |name| upload(name, stored.fetch(name, name)) }
    @stand_in.on("PATCH #{REPO}/releases/5")
  end

  private

  def draft
    upload_url = "#{@stand_in.url}#{UPLOADS}{?name,label}"
    @stand_in.on("POST #{REPO}/releases", { id: 5, tag_name: "v0.4.0", upload_url: }, 201)
  end

  def upload(name, stored) = @stand_in.on("POST #{UPLOADS}?#{URI.encode_www_form(name:)}", { name: stored }, 201)
end
