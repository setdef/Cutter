# frozen_string_literal: true

module Cutter
  module CallerRepository
    def self.title(env) = env.fetch("GITHUB_REPOSITORY").split("/").last.to_s

    def self.url(env) = "#{env.fetch('GITHUB_SERVER_URL')}/#{env.fetch('GITHUB_REPOSITORY')}"
  end
end
