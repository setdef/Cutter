# frozen_string_literal: true

require "support/canned_release"

# What a run of exe/release for a push to trunk wrote and asked.
UntaggedReleaseRun = Data.define(:status, :out, :err, :summary, :outputs, :requests)

class UntaggedReleaseRun
  MASK = /^::add-mask::.*\n/

  def released? = status.zero? && outputs.include?("published=true\n")

  def masks = out.scan(MASK).map(&:chomp)

  def shown = [out.gsub(MASK, ""), err, summary, outputs].join

  def tag_tokens
    # What authorized each request for a tag object, and each for its
    # reference, in the order the run made them.
    %w[tags refs].map do |path|
      requests.select { it.line == "POST #{CannedRelease::REPO}/git/#{path}" }.map { it.headers.fetch("authorization") }
    end
  end
end
