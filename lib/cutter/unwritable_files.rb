# frozen_string_literal: true

module Cutter
  class UnwritableFiles
    READS = "Cutter reads a version only as three numbers, none with a leading zero, or as a pre-release of the " \
            "form it makes, in the file's spelling"

    def initialize(stated, stand, version)
      @stated = stated
      @stand = stand
      @version = version
    end

    def problem(short)
      no_line(short) || unreadable(short) || @stated.doubtful.said(@version, short)
    end

    private

    def no_line(short)
      return if @stated.to_a.all?(&:version)

      "#{@stand}, so Cutter can't write #{@version} into them, and releases nothing from #{short}: put the " \
        "version-files setting right"
    end

    def unreadable(short)
      unread = @stated.unread or return

      "#{@stand}, and #{READS}, so it can't tell whether #{unread} is higher than #{@version}, and releases " \
        "nothing from #{short}: write a version it reads, such as #{@version}, into the files that state one"
    end
  end
end
