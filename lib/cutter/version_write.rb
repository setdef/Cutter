# frozen_string_literal: true

require_relative "hold"
require_relative "release_concerns"
require_relative "later_tag"
require_relative "stated_files"
require_relative "tagged"
require_relative "tip_file"

module Cutter
  class VersionWrite
    def initialize(preview, tag, stated)
      @preview = preview
      @tag = tag
      @stated = stated
    end

    # @dynamic tag
    attr_reader :tag

    def needed? = !other.empty?

    def held(commit) = unwritable(commit[0, 7].to_s) || LaterTag.new(@preview.news, Tagged.new(@tag, commit)).problem

    def unwritable(short)
      return if other.all?(&:version)

      message = "#{self}, so Cutter can't write #{version} into them, and releases nothing from #{short}: put the " \
                "version-files setting right"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.release(@tag, message)])
    end

    def to_s = "#{@stated} don't all state #{version}: #{other.join(', ')}"

    def write(checkout)
      tip = TipFiles.new(checkout, files)
      # A later commit that changed the files has a run of its own, which
      # decides what they state, so an older run never writes back a lower
      # version, or one a person wrote.
      return if tip.versions != @stated.versions

      tip.write(version)
      self
    end

    private

    def files = @preview.project.version_files

    def version = @tag.version.to_s

    def other = @stated.other_than(version)
  end
end
