# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "support/pin_text"
require "tasks/example_pins"

module PinnedDocs
  include PinText

  def setup
    super
    @root = File.realpath(Dir.mktmpdir)
  end

  def teardown
    FileUtils.remove_entry(root)
    super
  end

  private

  attr_reader :root

  def write(path, text)
    full = File.join(root, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.binwrite(full, text)
  end

  def read(path) = File.binread(File.join(root, path))

  def link(target, name)
    FileUtils.mkdir_p(File.join(root, File.dirname(name)))
    File.symlink(target, File.join(root, name))
  end

  def raise_pins = ExamplePins.new(root).raise_to("0.3.0", NEW_COMMIT)
end
