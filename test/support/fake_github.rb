# frozen_string_literal: true

require "cutter/job"

# An in-memory GitHub for the tests of the code that decides. It holds one
# repository's tags and releases and one run's jobs, and records each
# question it was asked and each release it published.
class FakeGitHub
  Published = Data.define(:tag, :title, :assets)

  attr_reader :requests

  def initialize(jobs: [], releases: [], lightweight_tags: [])
    @jobs = jobs
    @releases = releases
    @lightweight_tags = lightweight_tags
    @requests = []
  end

  def published = @requests.grep(Published)

  # Nothing is wrong with this GitHub, and the question isn't a request.
  def problem = nil

  def jobs
    @requests << :jobs
    @jobs
  end

  def release?(tag)
    @requests << :release?
    @releases.include?(tag)
  end

  def annotated_tag?(tag)
    @requests << :annotated_tag?
    !@lightweight_tags.include?(tag)
  end

  # Reads each asset as it publishes it, as GitHub would, since the files
  # may be gone once the call returns.
  def publish_release(tag:, title:, assets:)
    @requests << Published.new(tag, title, assets.transform_values { |path| File.binread(path) })
  end
end
