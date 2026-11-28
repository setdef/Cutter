# frozen_string_literal: true

require "fileutils"

# The file at a hook path: what is there, and writing the hook into it.
class HookFile
  def initialize(path, body, chmod)
    @path = path
    @body = body
    @chmod = chmod
  end

  def foreign?
    (File.exist?(@path) || File.symlink?(@path)) && (!File.file?(@path) || File.read(@path) != @body)
  end

  def write
    FileUtils.mkdir_p(File.dirname(@path))
    File.write(@path, @body)
    @chmod.call(0o755, @path)
  end

  def to_s
    @path
  end
end
