# frozen_string_literal: true

require_relative "hold"
require_relative "release_concerns"
require_relative "stated_files"
require_relative "version"

module Cutter
  class VersionStand
    READS = "Cutter reads a version only as three numbers, none with a leading zero, or as a pre-release of the " \
            "form it makes, in the file's spelling"

    def initialize(tag, stated)
      @tag = tag
      @stated = stated
    end

    def needed? = !other.empty?

    def versions = @stated.versions

    def files = @stated.files

    def ahead? = !ahead.empty?

    def ahead_said(commit)
      short = commit[0, 7]
      "#{StatedFiles.said(ahead)}, higher than #{version}, which this run previews as #{@tag}, so Cutter writes " \
        "nothing into the version files at #{short} and releases nothing from #{short} as #{@tag}: it never lowers " \
        "a version"
    end

    def unwritable(short) = no_line(short) || unreadable(short)

    def to_s = "#{@stated} don't all state #{version}: #{StatedFiles.said(other)}"

    private

    def no_line(short)
      return if other.all?(&:version)

      stopped("#{self}, so Cutter can't write #{version} into them, and doesn't release #{@tag} from #{short}: put " \
              "the version-files setting right")
    end

    def unreadable(short)
      unread = @stated.unread or return

      stopped("#{self}, and #{READS}, so it can't tell whether #{unread} is higher than #{version}, and doesn't " \
              "release #{@tag} from #{short}: write a version it reads, such as #{version}, into the files that " \
              "state one")
    end

    def stopped(message) = Hold.new(message, :warning, concerns: [ReleaseConcerns.release(@tag, message)])

    def ahead = @stated.ahead_of(Version.parse(version))

    def version = @tag.version.to_s

    def other = @stated.other_than(Version.parse(version))
  end
end
