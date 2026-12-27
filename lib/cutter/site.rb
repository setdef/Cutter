# frozen_string_literal: true

require "uri"
require_relative "github/exchange"

module Cutter
  class Site
    def self.asked(request) = "#{request.method} #{request.path}"

    def initialize(url, log, timeouts)
      @base = URI("#{url.chomp('/')}/")
      @log = log
      @timeouts = timeouts
    end

    def host = @base.host.to_s

    def link(path) = URI.join(@base, path)

    def answer(request)
      request["User-Agent"] = "Cutter"
      GitHub::Exchange.new(request, @timeouts, @log).answer
    end
  end
end
