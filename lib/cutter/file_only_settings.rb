# frozen_string_literal: true

require_relative "backports"
require_relative "declared_files"

module Cutter
  class FileOnlySettings
    def initialize(values = {})
      @values = values
      @version_files = nil
    end

    def backports = Backports.read(@values["backports"].to_h)

    def version_files = @version_files ||= DeclaredFiles.of(@values)
  end
end
