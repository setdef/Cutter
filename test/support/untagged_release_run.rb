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
    # What authorized the request that made the tag object, and the one that
    # made its reference.
    %w[tags refs].map do |path|
      requests.find { it.line == "POST #{CannedRelease::REPO}/git/#{path}" }.headers.fetch("authorization")
    end
  end
end
