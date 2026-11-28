# frozen_string_literal: true

require "fileutils"
require "tmpdir"

class Fixtures
  ROOT = File.expand_path("../fixtures", __dir__)

  def initialize(group)
    @directory = File.join(ROOT, group)
  end

  def path(name) = File.join(@directory, name)

  # Copies each fixture NAME.rb.txt into a temporary folder as NAME.rb, and
  # yields their paths there.
  def as_ruby_files(*names)
    Dir.mktmpdir { |directory| yield copies(names, directory) }
  end

  private

  def copies(names, directory) = names.map { |name| copy(name, directory) }

  def copy(name, directory)
    File.join(directory, "#{name}.rb").tap { |target| FileUtils.cp(path("#{name}.rb.txt"), target) }
  end
end
