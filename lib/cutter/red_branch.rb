# frozen_string_literal: true

require_relative "hold"
require_relative "prepared_note"

module Cutter
  class RedBranch < Hold
    # When the run turns the branch green, its release job starts another for
    # what waits.
    NOTE = PreparedNote.new({ red: true })

    def initialize(branch)
      super("#{branch} is red, so this run releases nothing. Cutter releases what waits once #{branch} is green.",
            :summary)
      @note = NOTE
    end

    def keep(path) = @note.write(path)
  end
end
