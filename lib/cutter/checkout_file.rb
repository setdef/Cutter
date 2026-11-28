# frozen_string_literal: true

module Cutter
  class CheckoutFile
    def initialize(folder, path)
      @folder = folder
      @parts = path.split("/")
    end

    def place
      file = steps.last.to_s
      file if inside? && File.file?(file)
    end

    private

    def steps = @parts.each_index.map { File.join(@folder, *@parts.take(it + 1)) }

    def inside?
      # A symbolic link could take the read or the write outside the
      # checkout, and so could `..`. Windows takes a backslash for a
      # separator, so a part with one could mean `..` or another folder
      # there, and means a file of its own name elsewhere.
      @parts.none? { %w[. ..].include?(it) || it.empty? || it.include?("\\") } && steps.none? { File.symlink?(it) }
    end
  end
end
