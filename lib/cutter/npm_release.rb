# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "npm/stopped_shipment"
require_relative "release_tag"
require_relative "unpublishable"

module Cutter
  class NpmRelease
    def initialize(prefix, tag, step)
      @prefix = prefix
      @tag = tag
      @version = ReleaseTag.version(tag)
      @step = step
    end

    def key = "npm #{@tag}"

    def to_s = @tag

    def load(artifact, publishing)
      packages = artifact.packages(@prefix)
      packages.empty? ? none(artifact) : publishing.load(packages, @version)
    rescue GitHub::Error, Unpublishable
      Npm::StoppedShipment.of([$ERROR_INFO.to_s])
    end

    private

    def none(artifact)
      text = "#{artifact} holds no .tgz file of #{@tag}, or this run didn't upload it"
      return Npm::StoppedShipment.of([text]) if @prefix.empty?

      # Not every package of a repository has to be one of npm's.
      @step.notice("#{text}, so Cutter published nothing of it to npm")
      Npm::StoppedShipment.new([])
    end
  end
end
