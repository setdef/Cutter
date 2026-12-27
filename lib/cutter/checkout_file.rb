# frozen_string_literal: true

module Cutter
  class CheckoutFile
    NOT_A_FILE = "is not a file"
    LINKED = "is a symbolic link, or is in a folder that is one, and Cutter reads and writes no changelog " \
             "through one"

    def initialize(folder, path)
      @folder = folder
      @parts = path.split("/")
    end

    def place = (file unless problem)

    def spot = (file if plain? && !linked?)

    def problem
      return NOT_A_FILE unless plain?
      return LINKED if linked?

      found
    end

    def linked?
      # A symbolic link could take the read or the write outside the
      # checkout, as `..` could.
      steps.any? { File.symlink?(it) }
    end

    private

    def plain?
      # Windows takes a backslash for a separator, so a part with one could
      # mean `..` or another folder there, and means a file of its own name
      # elsewhere.
      @parts.none? { %w[. ..].include?(it) || it.empty? || it.include?("\\") }
    end

    def found
      return "does not exist" unless File.exist?(file)

      NOT_A_FILE unless File.file?(file)
    end

    def file = steps.last.to_s

    def steps = @parts.each_index.map { File.join(@folder, *@parts.take(it + 1)) }
  end
end
