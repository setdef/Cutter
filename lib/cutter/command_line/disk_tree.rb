# frozen_string_literal: true

require_relative "../checkout_file"
require_relative "disk_file"

module Cutter
  module CommandLine
    class DiskTree
      def initialize(repository)
        @repository = repository
      end

      def paths = @repository.files.select { it.valid_encoding? && place(it) }

      def text(path) = place(path)&.then { DiskFile.new(it, path).text }

      private

      def place(path) = CheckoutFile.new(@repository.root, path).place
    end
  end
end
