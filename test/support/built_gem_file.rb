# frozen_string_literal: true

require "rubygems/package"
require "tmpdir"

module BuiltGemFile
  # What `gem build` asks of every gem, beside its name and version.
  STATED = proc do |gem|
    gem.summary = "Bills"
    gem.authors = ["Acme"]
  end

  def self.of(name, version)
    # The bytes of a gem as `gem build` writes it.
    spec = Gem::Specification.new(name, version, &STATED)
    Dir.mktmpdir { |folder| bytes(spec, File.join(folder, "built.gem")) }
  end

  def self.bytes(spec, path)
    Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(spec, true, false, path) }
    File.binread(path)
  end
end
