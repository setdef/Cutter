# frozen_string_literal: true

require_relative "build_form"
require_relative "declared_call"
require_relative "declared_files"
require_relative "project"

module Cutter
  class DeclaredProject < Project
    def initialize(changelog, line, mark = "v")
      # Cutter reads the declared line and writes no file, so the project
      # declares no version files and Cutter finds none.
      super(changelog, DeclaredFiles.new([]), BuildForm.new(mark:))
      @line = line
    end

    def call(github, news) = DeclaredCall.new(@line.at(github, news.commit), news, self)
  end
end
