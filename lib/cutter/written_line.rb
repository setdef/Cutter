# frozen_string_literal: true

require_relative "stated_file"
require_relative "version"

module Cutter
  class WrittenLine
    def initialize(file, version)
      @file = file
      @version = version
    end

    def path = @file.path

    def raises?(text)
      # Cutter writes a version over a lower one, and never lowers one, so
      # a line that stated a higher version, or one it can't read, was
      # changed by something else.
      stated = @file.stated(text).to_s
      stated == @version || (StatedFile::THREE_NUMBERS.match?(stated) &&
                             Version.parse(stated) < Version.parse(@version))
    end

    def written(text) = @file.written(text, @version)
  end
end
