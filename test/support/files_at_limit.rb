# frozen_string_literal: true

require "cutter/build_cop/changed_files"

module FilesAtLimit
  def at_limit = Array.new(Cutter::BuildCop::ChangedFiles::LIMIT) { "lib/part#{it}.rb" }
end
