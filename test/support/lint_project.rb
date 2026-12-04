# frozen_string_literal: true

require "support/scratch_repository"
require "support/symbolic_links"

class LintProject
  def initialize(files)
    # A git repository of these files, and of these symbolic links, each a
    # name and the path it points at.
    @files = files
    @links = {}
  end

  def add(files) = @files.merge!(files)

  def remove(path) = @files.delete(path)

  def link(name, target) = @links.store(name, target)

  def open
    ScratchRepository.open(@files) do |root|
      SymbolicLinks.make(root, @links)
      yield root
    end
  end
end
