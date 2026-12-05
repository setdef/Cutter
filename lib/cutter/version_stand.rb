# frozen_string_literal: true

require_relative "hold"
require_relative "release_concerns"

module Cutter
  class VersionStand
    def initialize(tag, stated)
      @tag = tag
      @stated = stated
    end

    def needed? = !other.empty?

    def versions = @stated.versions

    def unwritable(short)
      return if other.all?(&:version)

      message = "#{self}, so Cutter can't write #{version} into them, and releases nothing from #{short}: put the " \
                "version-files setting right"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.release(@tag, message)])
    end

    def to_s = "#{@stated} don't all state #{version}: #{other.join(', ')}"

    private

    def version = @tag.version.to_s

    def other = @stated.other_than(version)
  end
end
