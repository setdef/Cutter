# frozen_string_literal: true

require_relative "discovery"
require_relative "stated_files"

module Cutter
  module UndeclaredFiles
    def self.at(github, news, folder) = StatedFiles.new(news.commit) { Discovery.new(github, news, folder).stated }

    def self.declared = []

    def self.none? = true
  end
end
