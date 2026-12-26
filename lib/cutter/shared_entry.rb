# frozen_string_literal: true

require_relative "entry_name"
require_relative "package_name"
require_relative "shared_line"
require_relative "shared_paths"
require_relative "uncovered"

module Cutter
  class SharedEntry
    def initialize(declaration, place, names)
      @name = EntryName.new(declaration, place)
      form = declaration.key?("paths") ? SharedPaths : SharedLine
      @packages = names.map { form.new(declaration, PackageName.new(it), self) }
    end

    # @dynamic name
    attr_reader :name

    def package(at) = @packages.fetch(at)

    def lacking(texts)
      # A package that no other requires has no such place, so an entry is a
      # problem only when no package has one.
      return [] if @packages.any? { it.any?(texts) }

      [Uncovered.new(name, "#{name} covers no place that states a version of any package", name.sought)]
    end
  end
end
