# frozen_string_literal: true

require "fileutils"
require "tmpdir"

class ArtifactFolder
  def self.open(files, &)
    Dir.mktmpdir { |folder| new(folder).write(files, &) }
  end

  def initialize(folder)
    @folder = folder
  end

  def write(files)
    files.each { |path, content| add(path, content) }
    yield @folder
  end

  private

  def add(path, content)
    file = File.join(@folder, path)
    FileUtils.mkdir_p(File.dirname(file))
    # The bytes a test gives, where Ruby on Windows would write a carriage
    # return before each line feed.
    File.binwrite(file, content)
  end
end
