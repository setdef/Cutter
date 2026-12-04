# frozen_string_literal: true

module Cutter
  module FilePath
    def self.parts(path) = path.split("/", -1)

    def self.file?(path) = parts(path).none? { %w[. ..].include?(it) || it.empty? }
  end
end
