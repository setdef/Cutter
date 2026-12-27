# frozen_string_literal: true

require "fileutils"
require_relative "checkout_file"

module Cutter
  module CheckoutFiles
    def paths = @git.run(%w[ls-files -z]).split("\0").select { it.valid_encoding? && place(it) }

    def read(path) = place(path)&.then { File.binread(it).force_encoding(Encoding::UTF_8) }

    def write(path, text) = File.binwrite(place(path).to_s, text)

    def put(path, text)
      place = CheckoutFile.new(@folder, path).spot or raise ArgumentError, "#{path} is no place for a file"
      FileUtils.mkdir_p(File.dirname(place))
      File.binwrite(place, text)
    end

    private

    def place(path) = CheckoutFile.new(@folder, path).place
  end
end
