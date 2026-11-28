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
      # checkout, and so could `..`.
      @parts.none? { %w[. ..].include?(it) || it.empty? } && steps.none? { File.symlink?(it) }
    end
  end
end
