# frozen_string_literal: true

require "json"
require "rubygems/package"
require "stringio"
require "zlib"

class NpmTarball
  def self.of(manifest, folder: "package")
    # The bytes of a package as npm packs one: a gzipped tar with every file in
    # one folder, `package` unless the test gives another.
    holding("#{folder}/index.js" => "", "#{folder}/package.json" => JSON.generate(manifest))
  end

  def self.holding(files) = new.with(files)

  def initialize
    @tar = StringIO.new("".b)
    @writer = Gem::Package::TarWriter.new(@tar)
  end

  def with(files)
    files.each { |name, text| add(name, text) }
    @writer.close
    Zlib.gzip(@tar.string)
  end

  private

  def add(name, text) = @writer.add_file_simple(name, 0o644, text.bytesize) { it.write(text) }
end
